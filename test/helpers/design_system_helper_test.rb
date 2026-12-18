require 'test_helper'
require_relative '../../app/helpers/design_system_helper'

class DesignSystemHelperTest < ActionView::TestCase
  def setup
    @registry = DesignSystem::Registry
  end

  def teardown
    @registry = nil
  end

  test 'brand' do
    controller.stubs(brand: 'geoff')

    assert_equal 'geoff', brand
  end

  test 'ds_fixed_elements returns correct instance' do
    controller.stubs(brand: 'govuk')

    instance = ds_fixed_elements

    assert_instance_of DesignSystem::Components::FixedElements, instance
    assert_equal 'govuk', instance.brand
  end

  test 'ds_fixed_elements without a block can be configured and rendered' do
    controller.stubs(brand: 'govuk')

    instance = ds_fixed_elements
    instance.main_heading 'Headings'
    @output_buffer = instance.render

    assert_select('h1.govuk-heading-xl', text: 'Headings')
  end

  test 'ds_fixed_elements responds to block' do
    block_excuted = false

    controller.stubs(brand: 'govuk')
    ds_fixed_elements do |_ds|
      block_excuted = true
    end
    assert block_excuted
  end

  test 'ds_timeago generates correct HTML' do
    date = Time.now

    result = ds_timeago(date)
    content = I18n.l(date, format: :long)

    assert_includes result, '<time'
    assert_includes result, 'data-controller="timeago"'
    assert_includes result, "data-timeago-datetime-value=\"#{date.iso8601}\""
    assert_includes result, 'data-timeago-refresh-interval-value="60000"'
    assert_includes result, 'data-timeago-add-suffix-value="true"'
    assert_includes result, "title=\"#{content}\""
  end

  test 'ds_form_with builds a form from a url with no model' do
    controller.stubs(brand: 'govuk')

    @output_buffer = ds_form_with(url: '/reset_password') do |f|
      f.ds_submit('Submit')
    end

    assert_select('form[action="/reset_password"]')
    assert_select('form button', text: 'Submit')
  end

  test 'ds_render_template rejects unregistered brands and unknown layouts' do
    controller.stubs(brand: 'unknown')
    assert_raises(ArgumentError) { ds_render_template }

    controller.stubs(brand: 'govuk')
    assert_raises(ArgumentError) { ds_render_template('unknown') }
  end

  test 'ds_start_button keeps its own classes, href and role' do
    controller.stubs(brand: 'govuk')

    @output_buffer = ds_start_button('Start', '/start', class: 'extra', href: '/unknown', role: 'link')

    assert_select 'a.govuk-button.govuk-button--start.extra[href="/start"][role="button"]'
  end
end
