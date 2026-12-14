# frozen_string_literal: true

require 'test_helper'

module DesignSystem
  module Nhsuk
    module Components
      # This tests the nhsuk fixed elements component
      class FixedElementsTest < ActionView::TestCase
        include DesignSystemHelper

        setup do
          @brand = 'nhsuk'
          @controller.stubs(:brand).returns(@brand)
        end

        test 'rendering a main heading' do
          @output_buffer = ds_fixed_elements do |ds|
            ds.main_heading 'Headings'
          end

          assert_select('h1.nhsuk-heading-xl', text: 'Headings')
        end

        test 'rendering a main heading with a caption' do
          @output_buffer = ds_fixed_elements do |ds|
            ds.main_heading 'Headings', caption: 'Typography'
          end

          assert_select('span.nhsuk-caption-m', text: 'Typography')
          assert_select('h1.nhsuk-heading-xl', text: 'Headings')
        end

        test 'using both backlink and breadcrumbs raises' do
          assert_raises(ArgumentError, 'Cannot use both backlink and breadcrumbs') do
            ds_fixed_elements do |ds|
              ds.breadcrumb 'Home', root_path
              ds.backlink 'Back', root_path
            end
          end
        end

        test 'backlink and breadcrumbs from separate calls raises' do
          ds_fixed_elements { |ds| ds.breadcrumb 'Home', root_path }

          assert_raises(ArgumentError, 'Cannot use both backlink and breadcrumbs') do
            ds_fixed_elements { |ds| ds.backlink 'Back', root_path }
          end
        end

        test 'lead paragraph from separate calls raises' do
          ds_fixed_elements { |ds| ds.lead_paragraph 'First' }

          assert_raises(ArgumentError, 'Lead paragraph can only be used once per page') do
            ds_fixed_elements { |ds| ds.lead_paragraph 'Second' }
          end
        end

        test 'rendering a collector twice does not duplicate breadcrumbs or backlink' do
          crumbs = ds_fixed_elements
          crumbs.breadcrumb 'Home', root_path
          2.times { crumbs.render }
          @rendered = @view_flow.get(:breadcrumbs)
          assert_select('nav', count: 1)

          @view_flow = ActionView::OutputFlow.new
          back = ds_fixed_elements
          back.backlink 'Back', root_path
          2.times { back.render }
          @rendered = @view_flow.get(:backlink)
          assert_select('a.nhsuk-back-link', count: 1)
        end

        test 'backlink with no arguments reads the backlink' do
          fixed_elements = ds_fixed_elements

          assert_nil fixed_elements.backlink
          fixed_elements.backlink nil, root_path
          assert_equal({ label: 'Back', path: root_path }, fixed_elements.backlink)
          assert_raises(ArgumentError) { fixed_elements.backlink 'Back' }
        end
      end
    end
  end
end
