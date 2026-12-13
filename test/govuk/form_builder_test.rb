require 'test_helper'
require 'design_system/govuk/test_helpers/form_builder_testable'
require_relative '../support/form_builder_brand_tests'

module Govuk
  class FormBuilderTest < ActionView::TestCase
    include DesignSystem::Govuk::TestHelpers::FormBuilderTestable
    include FormBuilderBrandTests

    def setup
      @brand = 'govuk'
      @builder = DesignSystem::Govuk::FormBuilder
      @visually_hidden_class = 'govuk-visually-hidden'
      @controller.stubs(:brand).returns(@brand)
    end

    test 'ds_password_field' do
      @output_buffer = ds_form_with(model: assistants(:one), builder: @builder) do |f|
        f.ds_password_field(:title)
      end

      assert_password_field('Title')
    end

    test 'ds_password_field with hint' do
      @output_buffer = ds_form_with(model: assistants(:one), builder: @builder) do |f|
        f.ds_password_field(:title, hint: 'This is a hint')
      end

      assert_password_field('Title', described_by: 'assistant_title_hint') do
        hint = assert_select("div.#{@brand}-hint", 'This is a hint').first
        assert_equal 'assistant_title_hint', hint['id']
      end
    end

    test 'ds_password_field with options' do
      @output_buffer = ds_form_with(model: assistants(:one), builder: @builder) do |f|
        f.ds_password_field(:title, class: 'geoff', placeholder: 'bar')
      end

      assert_password_field('Title', input_selector: 'input[type=password][placeholder=bar]', extra_input_class: 'geoff')
    end

    test 'ds_password_field with pirate locale' do
      I18n.with_locale :pirate do
        @output_buffer = ds_form_with(model: assistants(:one), builder: @builder) do |f|
          f.ds_password_field(:title)
        end

        assert_password_field('Title, yarr')
      end
    end

    private

    # Asserts the GOV.UK password input and its show password button. The block runs between the label and the input.
    def assert_password_field(label, input_selector: 'input[type=password]', extra_input_class: nil, described_by: nil)
      assert_select('form') do
        assert_select("div.#{@brand}-form-group.#{@brand}-password-input") do
          assert_select("label.#{@brand}-label", label)
          yield if block_given?

          assert_select("div.#{@brand}-input__wrapper.#{@brand}-password-input__wrapper") do
            input = assert_select(input_selector).first
            assert_equal ["#{@brand}-input #{@brand}-password-input__input #{@brand}-js-password-input-input",
                          extra_input_class].compact.join(' '), input['class']
            assert_equal 'false', input['spellcheck']
            assert_equal 'current-password', input['autocomplete']
            assert_equal 'none', input['autocapitalize']
            assert_nil input['value']
            assert_equal described_by, input['aria-describedby'] if described_by

            button = assert_select('button[type=button]').first
            assert_equal "#{@brand}-button", button['data-module']
            assert_equal "#{@brand}-button #{@brand}-button--secondary #{@brand}-password-input__toggle #{@brand}-js-password-input-toggle",
                         button['class']
            assert_equal 'assistant_title', button['aria-controls']
            assert_equal 'Show password', button['aria-label']
            assert_equal 'hidden', button['hidden']
          end
        end
      end
    end
  end
end
