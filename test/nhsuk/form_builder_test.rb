require 'test_helper'
require 'design_system/govuk/test_helpers/form_builder_testable'
require_relative '../support/form_builder_brand_tests'

module Nhsuk
  class FormBuilderTest < ActionView::TestCase
    include DesignSystem::Govuk::TestHelpers::FormBuilderTestable
    include FormBuilderBrandTests

    def setup
      @brand = 'nhsuk'
      @builder = DesignSystem::Nhsuk::FormBuilder
      @visually_hidden_class = 'nhsuk-u-visually-hidden'
      @controller.stubs(:brand).returns(@brand)
    end

    test 'builders of different brands do not share or change the global gem brand' do
      original_brand = GOVUKDesignSystemFormBuilder.config.brand
      # Build a GOV.UK form, then an NHS form before the GOV.UK one renders,
      # as can happen when two requests for different brands overlap.
      govuk = DesignSystem::Govuk::FormBuilder.new(:assistant, assistants(:one), self, {})
      nhsuk = DesignSystem::Nhsuk::FormBuilder.new(:assistant, assistants(:one), self, {})

      govuk_html = Nokogiri::HTML5.fragment(govuk.ds_text_field(:title, label: { hidden: true }))
      nhsuk_html = Nokogiri::HTML5.fragment(nhsuk.ds_text_field(:title, label: { hidden: true }))

      assert_select(govuk_html, 'div.govuk-form-group input.govuk-input')
      assert_select(govuk_html, 'label.govuk-label span.govuk-visually-hidden', 'Title')
      assert_select(govuk_html, '[class*=nhsuk]', 0)

      assert_select(nhsuk_html, 'div.nhsuk-form-group input.nhsuk-input')
      assert_select(nhsuk_html, 'label.nhsuk-label span.nhsuk-u-visually-hidden', 'Title')
      assert_select(nhsuk_html, '[class*=govuk]', 0)

      assert_equal original_brand, GOVUKDesignSystemFormBuilder.config.brand
    end

    test 'ds_password_field' do
      @output_buffer = ds_form_with(model: assistants(:one), builder: @builder) do |f|
        f.ds_password_field(:title)
      end

      assert_select('form') do
        assert_select("div.#{@brand}-form-group[data-controller='ds--show-password']") do
          assert_select("label.#{@brand}-label", 'Title')

          input = assert_select('input[type=password]').first
          assert_equal "#{@brand}-input", input['class']
          assert_equal 'current-password', input['autocomplete']
          assert_equal 'password', input['data-ds--show-password-target']
          assert_nil input['value']

          button = assert_select('button[type=button]').first
          assert_equal "#{@brand}-button #{@brand}-button--secondary", button['class']
          assert_equal 'Show password', button['aria-label']
          assert_equal "#{@brand}-button", button['data-module']
          assert_equal 'click->ds--show-password#toggle', button['data-action']
        end
      end
    end

    test 'ds_password_field with error' do
      assistant = Assistant.new
      refute assistant.valid?

      @output_buffer = ds_form_with(model: assistant, builder: @builder) do |f|
        f.ds_password_field(:title)
      end

      assert_select('form') do
        assert_select("div.#{@brand}-form-group[data-controller='ds--show-password']") do
          assert_select("label.#{@brand}-label", 'Title')

          input = assert_select('input[type=password]').first
          assert_equal "#{@brand}-input #{@brand}-input--error", input['class']
          assert_equal 'current-password', input['autocomplete']
          assert_equal 'password', input['data-ds--show-password-target']
          assert_nil input['value']
        end
      end
    end
  end
end
