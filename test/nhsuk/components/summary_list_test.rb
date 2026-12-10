require 'test_helper'

module DesignSystem
  module Nhsuk
    module Components
      # This tests the nhsuk summary list component
      class SummaryListTest < ActionView::TestCase
        include DesignSystemHelper
        include SharedSummaryListTests

        setup do
          @brand = 'nhsuk'
          @controller.stubs(:brand).returns(@brand)
        end

        test 'renders a basic nhsuk summary list' do
          @output_buffer = ds_summary_list do |list|
            list.add_row(key: 'X', value: 'Y')
          end

          assert_select('dl.nhsuk-summary-list')
          assert_select('div.nhsuk-summary-list__row')
          assert_select('dt.nhsuk-summary-list__key', text: 'X')
          assert_select('dd.nhsuk-summary-list__value', text: 'Y')
        end
      end
    end
  end
end
