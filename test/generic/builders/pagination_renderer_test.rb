require 'test_helper'
require 'will_paginate/array'

module DesignSystem
  module Generic
    module Builders
      # This tests the generic pagination renderer under a non-NHS brand
      class PaginationRendererTest < ActionView::TestCase
        include WillPaginate::ActionView

        setup do
          WillPaginate::ActionView::LinkRenderer.any_instance.stubs(:url).returns('/?page=1')
        end

        test 'icons use only brand-derived classes' do
          @assistants = [Assistant.new(title: '1'), Assistant.new(title: '2'), Assistant.new(title: '3')]
                        .paginate(page: 2, per_page: 1)

          @output_buffer = will_paginate(@assistants, renderer: PaginationRenderer.new(self))

          assert_select 'svg.generic-icon.generic-icon--arrow-left'
          assert_select 'svg.generic-icon.generic-icon--arrow-right'
          assert_not_includes @output_buffer, 'nhsuk-'
        end
      end
    end
  end
end
