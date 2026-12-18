# frozen_string_literal: true

require 'test_helper'
require_relative '../../support/fixed_elements_brand_tests'

module DesignSystem
  module Govuk
    module Components
      # This tests the govuk fixed elements component
      class FixedElementsTest < ActionView::TestCase
        include DesignSystemHelper
        include FixedElementsBrandTests

        setup do
          @brand = 'govuk'
          @controller.stubs(:brand).returns(@brand)
        end

        test 'rendering a main heading' do
          @output_buffer = ds_fixed_elements do |ds|
            ds.main_heading 'Headings'
          end

          assert_select('h1.govuk-heading-xl', text: 'Headings')
        end

        test 'rendering a main heading with a caption' do
          @output_buffer = ds_fixed_elements do |ds|
            ds.main_heading 'Headings', caption: 'Typography'
          end

          assert_select('span.govuk-caption-m', text: 'Typography')
          assert_select('h1.govuk-heading-xl', text: 'Headings')
        end
      end
    end
  end
end
