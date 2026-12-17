require "bundler/setup"

APP_RAKEFILE = File.expand_path("test/dummy/Rakefile", __dir__)
load "rails/tasks/engine.rake"

load "rails/tasks/statistics.rake"

require "bundler/gem_tasks"
require 'ndr_dev_support/tasks'

# This class is responsible for building the JavaScript for the design system.
class JsBuilder
  extend Rake::FileUtilsExt

  def self.build(watch: false)
    require 'fileutils'
    require 'tmpdir'

    # Install exactly what package-lock.json records, without running dependency install hooks.
    sh 'npm ci --ignore-scripts --no-audit --no-fund'

    output_dir = "public/design_system/static/design_system-#{DesignSystem::VERSION}"
    return watch_build(output_dir) if watch

    # Build into a temp dir and only replace the published bundle once esbuild has succeeded.
    Dir.mktmpdir('design_system-js') do |staging_dir|
      sh esbuild_command("#{staging_dir}/design_system.js")

      remove_old_builds
      mkdir_p(output_dir)
      mv "#{staging_dir}/design_system.js", "#{output_dir}/design_system.js"
    end
  end

  def self.watch_build(output_dir)
    remove_old_builds
    mkdir_p(output_dir)

    puts "Watching for changes... Press Ctrl+C to stop"
    trap('INT') do
      puts "\nStopping watch mode"
      exit
    end

    sh "#{esbuild_command("#{output_dir}/design_system.js")} --watch"
  end

  def self.esbuild_command(outfile)
    "npx esbuild app/javascript/design_system/index.js --bundle --outfile=#{outfile} --format=esm"
  end

  def self.remove_old_builds
    FileUtils.rm_rf(Dir.glob('public/design_system/static/design_system-*'))
  end
end

namespace :js do
  desc 'Build the JavaScript for the design system'
  task :build do
    JsBuilder.build(watch: false)
  end

  desc 'Watch for changes and rebuild the JavaScript for the design system'
  task :watch do
    JsBuilder.build(watch: true)
  end
end

desc 'Deploy the gem to RubyGems.org'
task deploy_to_rubygems: 'js:build' do
  # Check for the bundle itself: an empty or missing output directory must never be published.
  unless File.file?("public/design_system/static/design_system-#{DesignSystem::VERSION}/design_system.js")
    raise "JavaScript bundle not built. Please run `rake js:build` before deploying."
  end

  sh 'gem build'

  filename = "design_system-#{DesignSystem::VERSION}.gem"
  raise "Gem file #{filename} not found. Please ensure the gem was built successfully." unless File.exist?(filename)

  sh "gem push #{filename}"

  # remove the built gem file after pushing
  rm filename
end
