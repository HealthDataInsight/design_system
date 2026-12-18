require 'fileutils'
require 'pathname'

# Vendors a GOV.UK or NHS.UK Frontend release into the engine.
module FrontendHelpers
  ASSETS_PATH = 'public/design_system/static'.freeze
  STYLESHEET_PATH = 'app/assets/stylesheets/design_system'.freeze
  ENGINE_PATH = 'lib/design_system/engine.rb'.freeze

  # Per-brand differences in what each frontend package ships.
  BRANDS = {
    'govuk' => {
      example_version: '5.9.0',
      scss_dirs: %w[components core helpers objects overrides settings tools utilities vendor],
      scss_root_files: %w[_base.scss all.scss index.scss],
      js_files: %w[govuk-frontend.min.js govuk-frontend.min.js.map]
    },
    'nhsuk' => {
      example_version: '9.3.0',
      scss_dirs: %w[components core],
      scss_root_files: %w[index.scss nhsuk.scss],
      js_files: %w[nhsuk.js nhsuk-frontend.min.js nhsuk-frontend.min.js.map]
    }
  }.freeze

  def self.application_layout_path(brand)
    "app/views/layouts/#{brand}/application.html.erb"
  end

  def self.versioned_dir(version, brand)
    "#{brand}-frontend-#{version}"
  end

  def self.semantic_version(version)
    "v#{version}"
  end

  def self.remove_existing_versions(brand)
    [ASSETS_PATH, STYLESHEET_PATH].each do |base_path|
      FileUtils.rm_rf(Dir.glob("#{base_path}/#{brand}-frontend-*"))
    end
  end

  # Lifecycle scripts are skipped: only the published dist/ files are vendored.
  def self.npm_install(version, brand)
    system('npm', 'install', '--ignore-scripts', '--no-audit', '--no-fund', "#{brand}-frontend@#{version}",
           exception: true)
  end

  def self.update_version_in_file(file_path, version, brand)
    content = File.read(file_path)
    content.gsub!(/#{brand}-frontend-\d+\.\d+\.\d+/, versioned_dir(version, brand))
    File.write(file_path, content)
  end

  def self.validate_version(version, brand)
    return if version&.match?(/\A\d+\.\d+\.\d+\z/)

    example = "rake app:make_#{brand}\\[#{BRANDS[brand][:example_version]}\\]"
    raise "Please provide a version number in the format x.x.x (e.g., #{example})"
  end

  def self.setup_directories(version, brand)
    [ASSETS_PATH, STYLESHEET_PATH].each do |path|
      FileUtils.mkdir_p("#{path}/#{versioned_dir(version, brand)}")
    end
  end

  def self.copy_scss_files(temp_dir, version, brand)
    base_path = "#{temp_dir}/node_modules/#{brand}-frontend/dist/#{brand}"
    target_base = "#{STYLESHEET_PATH}/#{versioned_dir(version, brand)}"

    # Copy SCSS files from directories
    BRANDS[brand][:scss_dirs].each do |dir|
      Dir.glob("#{base_path}/#{dir}/**/*.scss").each do |file|
        relative_path = file.gsub("#{base_path}/", '')
        target_path = "#{target_base}/#{relative_path}"
        FileUtils.mkdir_p(File.dirname(target_path))
        FileUtils.cp(file, target_path)
      end
    end

    # Copy root SCSS files
    BRANDS[brand][:scss_root_files].each do |file|
      FileUtils.cp("#{base_path}/#{file}", "#{target_base}/#{file}")
    end
  end

  def self.copy_assets_files(temp_dir, version, brand)
    FileUtils.cp_r(
      "#{temp_dir}/node_modules/#{brand}-frontend/dist/#{brand}/assets/.",
      "#{ASSETS_PATH}/#{versioned_dir(version, brand)}/"
    )
  end

  def self.copy_js_files(temp_dir, version, brand)
    base_path = "#{temp_dir}/node_modules/#{brand}-frontend/dist/#{brand}"
    target_base = "#{ASSETS_PATH}/#{versioned_dir(version, brand)}"

    BRANDS[brand][:js_files].each do |file|
      FileUtils.cp("#{base_path}/#{file}", "#{target_base}/#{file}")
    end
  end

  def self.remove_source_maps(version, brand)
    Dir.glob("#{STYLESHEET_PATH}/#{versioned_dir(version, brand)}/**/**/*.scss").each do |file|
      content = File.read(file)
      content.gsub!(%r{/\*# sourceMappingURL=.*\.scss\.map \*/\n?}, '')
      content = "#{content.rstrip}\n"
      File.write(file, content)
    end
  end
end

FrontendHelpers::BRANDS.each_key do |brand|
  desc "Update the #{brand.upcase} frontend to a specific version"
  task "make_#{brand}", [:version] do |_t, args|
    # An explicit version is required so each vendored upgrade is a deliberate, reviewable choice.
    version = args[:version]
    FrontendHelpers.validate_version(version, brand)

    temp_dir = Dir.mktmpdir("#{brand}-frontend")
    begin
      Dir.chdir(temp_dir) do
        FrontendHelpers.npm_install(version, brand)
      end

      # Only clear the vendored copy once the new version has installed successfully.
      FrontendHelpers.remove_existing_versions(brand)
      FrontendHelpers.setup_directories(version, brand)
      FrontendHelpers.copy_scss_files(temp_dir, version, brand)
      FrontendHelpers.copy_assets_files(temp_dir, version, brand)
      FrontendHelpers.copy_js_files(temp_dir, version, brand)

      FrontendHelpers.update_version_in_file(FrontendHelpers.application_layout_path(brand), version, brand)
      FrontendHelpers.update_version_in_file(FrontendHelpers::ENGINE_PATH, version, brand)
      FrontendHelpers.update_version_in_file("#{FrontendHelpers::STYLESHEET_PATH}/#{brand}.scss", version, brand)
      FrontendHelpers.remove_source_maps(version, brand)

      puts "Bumped #{brand.upcase} frontend to #{FrontendHelpers.semantic_version(version)}"
    ensure
      FileUtils.remove_entry_secure(temp_dir)
    end
  end
end
