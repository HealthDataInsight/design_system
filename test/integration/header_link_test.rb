require 'test_helper'

class HeaderLinkTest < ActionDispatch::IntegrationTest
  test 'nhsuk header logo links to the default root path' do
    get root_path(brand: 'nhsuk')

    assert_response :success
    assert_select 'a.nhsuk-header__service-logo[href=?]', root_path
  end

  test 'govuk header logo links to the default root path' do
    get root_path(brand: 'govuk')

    assert_response :success
    assert_select 'a.govuk-header__link--homepage[href=?]', root_path
  end

  test 'nhsuk header logo honours an overridden ds_root_path' do
    ApplicationController.any_instance.stubs(:ds_root_path).returns('/custom-home')

    get root_path(brand: 'nhsuk')

    assert_response :success
    assert_select 'a.nhsuk-header__service-logo[href="/custom-home"]'
  end

  test 'govuk header logo honours an overridden ds_root_path' do
    ApplicationController.any_instance.stubs(:ds_root_path).returns('/custom-home')

    get root_path(brand: 'govuk')

    assert_response :success
    assert_select 'a.govuk-header__link--homepage[href="/custom-home"]'
  end

  %w[nhsuk govuk].each do |brand|
    test "#{brand} header search submits the query as q" do
      original = ApplicationController.instance_method(:searchbar_url)
      ApplicationController.define_method(:searchbar_url) { @searchbar_url = '/search' }

      get root_path(brand:)

      assert_response :success
      assert_select 'form[action="/search"][method=get] input[type=search]', count: 1
      assert_select 'form[action="/search"] input[type=search][name=q]', count: 1
    ensure
      ApplicationController.define_method(:searchbar_url, original)
    end
  end
end
