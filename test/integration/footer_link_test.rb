require 'test_helper'

class FooterLinkTest < ActionDispatch::IntegrationTest
  { 'govuk' => 'govuk-footer__link', 'nhsuk' => 'nhsuk-footer__list-item-link' }.each do |brand, brand_class|
    test "#{brand} footer link keeps the brand class with a custom symbol class" do
      links = [{ name: 'Help', href: '/help', options: { class: 'custom' } }]
      ApplicationController.any_instance.stubs(:footer_links).returns(links)

      get root_path(brand:)

      assert_response :success
      assert_select "a.#{brand_class}.custom[href='/help']", text: 'Help'
    end

    test "#{brand} footer link merges a string class key into one class attribute" do
      links = [{ name: 'Help', href: '/help', options: { 'class' => 'custom', target: '_blank' } }]
      ApplicationController.any_instance.stubs(:footer_links).returns(links)

      get root_path(brand:)

      assert_response :success
      assert_select "a[href='/help']", count: 1 do |links|
        assert_equal "#{brand_class} custom", links.first['class']
        assert_equal '_blank', links.first['target']
      end
      assert_no_match(/<a [^>]*class="[^"]*"[^>]*class=/, response.body)
    end
  end
end
