require 'fileutils'
require 'tmpdir'

# Shared steps for the make_govuk / make_nhsuk tasks. Each brand's helpers module
# extends this and defines EXAMPLE_VERSION, SCSS_DIRS, SCSS_ROOT_FILES and JS_FILES.
module FrontendHelpers
  ASSETS_PATH = 'public/design_system/static'.freeze
  STYLESHEET_PATH = 'app/assets/stylesheets/design_system'.freeze
  ENGINE_PATH = 'lib/design_system/engine.rb'.freeze

  def make(version, brand)
    version ||= `npm view #{brand}-frontend version`.strip
    validate_version(version, brand)
    remove_existing_versions(brand)

    with_installed_package(version, brand) do |temp_dir|
      setup_directories(version, brand)
      copy_scss_files(temp_dir, version, brand)
      copy_assets_files(temp_dir, version, brand)
      copy_js_files(temp_dir, version, brand)
      update_versions(version, brand)
      remove_source_maps(version, brand)

      $stdout.puts "Bumped #{brand.upcase} frontend to #{semantic_version(version)}"
    end
  end

  # npm-installs the frontend into a temp dir, yields it, then cleans up.
  def with_installed_package(version, brand)
    temp_dir = Dir.mktmpdir("#{brand}-frontend")
    Dir.chdir(temp_dir) do
      npm_install(version, brand)
    end
    yield temp_dir
  ensure
    Dir.chdir(Dir.pwd) do
      system("npm uninstall #{brand}-frontend")
    end
    FileUtils.remove_entry_secure(temp_dir) if temp_dir
  end

  def update_versions(version, brand)
    ["app/views/layouts/#{brand}/application.html.erb", ENGINE_PATH, "#{STYLESHEET_PATH}/#{brand}.scss"].each do |path|
      update_version_in_file(path, version, brand)
    end
  end

  def versioned_dir(version, brand)
    "#{brand}-frontend-#{version}"
  end

  def semantic_version(version)
    "v#{version}"
  end

  def remove_existing_versions(brand)
    [ASSETS_PATH, STYLESHEET_PATH].each do |base_path|
      FileUtils.rm_rf(Dir.glob("#{base_path}/#{brand}-frontend-*"))
    end
  end

  def npm_install(version, brand)
    system('npm', 'install', "#{brand}-frontend@#{version}")
  end

  def update_version_in_file(file_path, version, brand)
    content = File.read(file_path)
    content.gsub!(/#{brand}-frontend-\d+\.\d+\.\d+/, versioned_dir(version, brand))
    File.write(file_path, content)
  end

  def validate_version(version, brand)
    return if version&.match?(/\A\d+\.\d+\.\d+\z/)

    raise 'Please provide a version number in the format x.x.x ' \
          "(e.g., rake app:make_#{brand}\\[#{self::EXAMPLE_VERSION}\\])"
  end

  def setup_directories(version, brand)
    [ASSETS_PATH, STYLESHEET_PATH].each do |path|
      FileUtils.mkdir_p("#{path}/#{versioned_dir(version, brand)}")
    end
  end

  def copy_scss_files(temp_dir, version, brand)
    base_path = "#{temp_dir}/node_modules/#{brand}-frontend/dist/#{brand}"
    target_base = "#{STYLESHEET_PATH}/#{versioned_dir(version, brand)}"

    # Copy SCSS files from directories
    self::SCSS_DIRS.each do |dir|
      Dir.glob("#{base_path}/#{dir}/**/*.scss").each do |file|
        relative_path = file.gsub("#{base_path}/", '')
        target_path = "#{target_base}/#{relative_path}"
        FileUtils.mkdir_p(File.dirname(target_path))
        FileUtils.cp(file, target_path)
      end
    end

    # Copy root SCSS files
    self::SCSS_ROOT_FILES.each do |file|
      FileUtils.cp("#{base_path}/#{file}", "#{target_base}/#{file}")
    end
  end

  def copy_assets_files(temp_dir, version, brand)
    FileUtils.cp_r(
      "#{temp_dir}/node_modules/#{brand}-frontend/dist/#{brand}/assets/.",
      "#{ASSETS_PATH}/#{versioned_dir(version, brand)}/"
    )
  end

  def copy_js_files(temp_dir, version, brand)
    base_path = "#{temp_dir}/node_modules/#{brand}-frontend/dist/#{brand}"
    target_base = "#{ASSETS_PATH}/#{versioned_dir(version, brand)}"

    self::JS_FILES.each do |file|
      FileUtils.cp("#{base_path}/#{file}", "#{target_base}/#{file}")
    end
  end

  # No-op by default; a brand module overrides it when its SCSS ships sourceMappingURL comments.
  def remove_source_maps(_version, _brand); end
end
