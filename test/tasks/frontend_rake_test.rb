require 'test_helper'
require 'rake'

# The dummy app usually loads this already; guard to avoid redefinition warnings.
load File.expand_path('../../lib/tasks/frontend.rake', __dir__) unless defined?(FrontendHelpers)

class FrontendRakeTest < ActiveSupport::TestCase
  test 'accepts a bare semantic version' do
    assert_nil FrontendHelpers.validate_version('5.11.1', 'govuk')
  end

  test 'rejects a version with trailing lines' do
    ["5.11.1\nunknown", "unknown\n5.11.1", "5.11.1\n"].each do |version|
      assert_raises(RuntimeError) { FrontendHelpers.validate_version(version, 'govuk') }
    end
  end

  test 'requires an explicit version' do
    FrontendHelpers::BRANDS.each_key do |brand|
      error = assert_raises(RuntimeError) { FrontendHelpers.validate_version(nil, brand) }
      assert_includes error.message, "make_#{brand}"
    end
  end

  test 'installs without a shell or lifecycle scripts' do
    FrontendHelpers.expects(:system).with('npm', 'install', '--ignore-scripts', '--no-audit', '--no-fund',
                                          'brand-frontend@5.11.1', exception: true).returns(true)
    FrontendHelpers.npm_install('5.11.1', 'brand')
  end

  test 'defines a make task for each brand' do
    Rake.with_application do
      silence_warnings { load File.expand_path('../../lib/tasks/frontend.rake', __dir__) }

      assert Rake::Task.task_defined?('make_govuk')
      assert Rake::Task.task_defined?('make_nhsuk')
    end
  end

  test 'make_* does not fall back to the latest published version' do
    task_source = File.read(File.expand_path('../../lib/tasks/frontend.rake', __dir__))

    assert_no_match(/npm view/, task_source)
  end

  test 'make_* only removes the existing version after a successful install' do
    task_source = File.read(File.expand_path('../../lib/tasks/frontend.rake', __dir__))

    assert_operator task_source.index('Helpers.npm_install('), :<, task_source.index('Helpers.remove_existing_versions(')
  end

  test 'make_* cleanup only removes the temp dir and runs no npm command in the project root' do
    task_source = File.read(File.expand_path('../../lib/tasks/frontend.rake', __dir__))

    assert_no_match(/npm uninstall/, task_source)
    assert_includes task_source, 'FileUtils.remove_entry_secure(temp_dir)'
  end

  test 'js:build installs from the lockfile without lifecycle scripts' do
    rakefile = File.read(File.expand_path('../../Rakefile', __dir__))

    assert_includes rakefile, "sh 'npm ci --ignore-scripts --no-audit --no-fund'"
    assert_no_match(/sh 'npm install/, rakefile)
  end

  test 'js:build only removes the old bundle after esbuild succeeds' do
    rakefile = File.read(File.expand_path('../../Rakefile', __dir__))
    build = rakefile[/def self\.build.*?\n  end\n/m]

    assert_operator build.index('sh esbuild_command('), :<, build.index('remove_old_builds')
  end

  test 'deploy_to_rubygems rebuilds and checks for the bundle file, not just its directory' do
    rakefile = File.read(File.expand_path('../../Rakefile', __dir__))

    assert_includes rakefile, "task deploy_to_rubygems: 'js:build' do"
    assert_includes rakefile, 'File.file?("public/design_system/static/design_system-#{DesignSystem::VERSION}/design_system.js")'
    assert_no_match(/Dir\.exist\?/, rakefile)
  end
end
