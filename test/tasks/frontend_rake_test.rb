require 'test_helper'
require 'rake'

load File.expand_path('../../lib/tasks/govuk.rake', __dir__)
load File.expand_path('../../lib/tasks/nhsuk.rake', __dir__)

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
  end
end
