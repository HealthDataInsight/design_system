require 'test_helper'

module DesignSystem
  module Govuk
    module Components
      # This tests the govuk summary list component
      class SummaryListTest < ActionView::TestCase
        include DesignSystemHelper
        include SharedSummaryListTests

        setup do
          @brand = 'govuk'
          @controller.stubs(:brand).returns(@brand)
        end

        test 'renders a basic govuk summary list' do
          @output_buffer = ds_summary_list do |list|
            list.add_row(key: 'X', value: 'Y')
          end

          assert_select('dl.govuk-summary-list')
          assert_select('div.govuk-summary-list__row')
          assert_select('dt.govuk-summary-list__key', text: 'X')
          assert_select('dd.govuk-summary-list__value', text: 'Y')
          # A single value renders inline, not wrapped in a govuk-body paragraph.
          assert_select('dd.govuk-summary-list__value p', count: 0)
        end

        test 'renders a summary list with a linked value' do
          @output_buffer = ds_summary_list do |list|
            list.add_row(key: 'Website') do |row|
              row.add_value('Visit', { path: 'https://example.com' })
            end
          end

          assert_select('dd.govuk-summary-list__value', text: 'Visit') do
            assert_select('a.govuk-link[href="https://example.com"]')
          end
        end
      end
    end
  end
end
