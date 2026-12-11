require 'test_helper'
require 'rake'

# The dummy app usually loads these already; guard to avoid redefinition warnings.
load File.expand_path('../../lib/tasks/govuk.rake', __dir__) unless defined?(GovukHelpers)
load File.expand_path('../../lib/tasks/nhsuk.rake', __dir__) unless defined?(NhsukHelpers)

class FrontendRakeTest < ActiveSupport::TestCase
  [GovukHelpers, NhsukHelpers].each do |helpers|
    test "#{helpers} accepts a bare semantic version" do
      assert_nil helpers.validate_version('5.11.1', 'brand')
    end

    test "#{helpers} rejects a version with trailing lines" do
      ["5.11.1\nunknown", "unknown\n5.11.1", "5.11.1\n"].each do |version|
        assert_raises(RuntimeError) { helpers.validate_version(version, 'brand') }
      end
    end

    test "#{helpers} requires an explicit version" do
      assert_raises(RuntimeError) { helpers.validate_version(nil, 'brand') }
    end

    test "#{helpers} installs without a shell or lifecycle scripts" do
      helpers.expects(:system).with('npm', 'install', '--ignore-scripts', '--no-audit', '--no-fund',
                                    'brand-frontend@5.11.1', exception: true).returns(true)
      helpers.npm_install('5.11.1', 'brand')
    end
  end

  %w[govuk nhsuk].each do |brand|
    test "make_#{brand} does not fall back to the latest published version" do
      task_source = File.read(File.expand_path("../../lib/tasks/#{brand}.rake", __dir__))

      assert_no_match(/npm view/, task_source)
    end

    test "make_#{brand} only removes the existing version after a successful install" do
      task_source = File.read(File.expand_path("../../lib/tasks/#{brand}.rake", __dir__))

      assert_operator task_source.index('Helpers.npm_install('), :<, task_source.index('Helpers.remove_existing_versions(')
    end
  end

  test 'js:build installs from the lockfile without lifecycle scripts' do
    rakefile = File.read(File.expand_path('../../Rakefile', __dir__))

    assert_includes rakefile, "sh 'npm ci --ignore-scripts --no-audit --no-fund'"
    assert_no_match(/sh 'npm install/, rakefile)
  end
end
