require 'test_helper'
require 'will_paginate/array'

module DesignSystem
  module Nhsuk
    module Builders
      # This tests the NHS pagination renderer
      class PaginationRendererTest < ActionView::TestCase
        include DesignSystemHelper
        include WillPaginate::ActionView

        setup do
          @brand = 'nhsuk'
          @controller.stubs(:brand).returns(@brand)
          WillPaginate::ActionView::LinkRenderer.any_instance.stubs(:url).returns('/?brand=nhsuk&page=1')
        end

        test 'rendering nhsuk pagination' do
          assistants = [
            Assistant.new(title: '1'),
            Assistant.new(title: '2')
          ]

          # Paginate the array
          @assistants = assistants.paginate(page: params[:page], per_page: 1)

          @output_buffer = ds_pagination(@assistants)

          assert_select('nav.nhsuk-pagination') do
            assert_select('ul.nhsuk-list.nhsuk-pagination__list') do
              assert_select('li.nhsuk-pagination-item--previous') do
                # Disabled prev/next is a role-less <span>, so it carries no aria-label
                # (prohibited there); its accessible name comes from the title text.
                assert_select 'span.nhsuk-pagination__link.disabled' do
                  assert_select 'span.nhsuk-pagination__title', text: 'Previous'
                end
                # Regression guard: the disabled control must not carry an aria-label.
                assert_select 'span.nhsuk-pagination__link.disabled[aria-label]', false
              end
            end
          end
        end

        test 'caller-supplied labels are escaped' do
          @assistants = [Assistant.new(title: '1'), Assistant.new(title: '2')].paginate(page: 1, per_page: 1)

          @output_buffer = ds_pagination(@assistants, previous_label: '<b>unknown</b>', next_label: '<b>unknown</b>')

          assert_select 'b', false
          assert_includes @output_buffer, '&lt;b&gt;unknown&lt;/b&gt;'
        end
      end
    end
  end
end
