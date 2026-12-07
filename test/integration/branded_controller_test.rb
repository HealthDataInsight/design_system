require 'test_helper'

class BrandedControllerTest < ActionDispatch::IntegrationTest
  test 'engine helper methods are not routable controller actions' do
    actions = ApplicationController.action_methods

    DesignSystem::Branded.public_instance_methods.each { |name| assert_not_includes actions, name.to_s }
  end

  %w[govuk nhsuk].each do |brand|
    test "#{brand} layout scripts carry the CSP nonce" do
      ActionDispatch::Request.any_instance.stubs(:content_security_policy_nonce).returns('abc')
      get root_path(brand:)

      assert_response :success
      assert_select 'body script:not([nonce])', false
    end
  end
end
