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

    test "#{helpers} installs without a shell" do
      helpers.expects(:system).with('npm', 'install', 'brand-frontend@5.11.1').returns(true)
      helpers.npm_install('5.11.1', 'brand')
    end
  end
end
