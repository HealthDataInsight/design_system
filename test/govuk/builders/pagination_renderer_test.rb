require 'test_helper'

module DesignSystem
  module Govuk
    module Builders
      # This tests the govuk pagination renderer
      class PaginationRendererTest < ActionView::TestCase
        include DesignSystemHelper
        include WillPaginate::ActionView
        include PaginationTestHelper

        setup do
          @brand = 'govuk'
          @controller.stubs(:brand).returns(@brand)
          WillPaginate::ActionView::LinkRenderer.any_instance.stubs(:url).returns('/?brand=govuk&page=1')
        end

        test 'rendering govuk pagination' do
          render_pagination(page: params[:page])

          assert_select('nav.govuk-pagination') do
            assert_select('li.govuk-pagination__item.govuk-pagination__item--current') do
              assert_select('a.govuk-link.govuk-pagination__link[aria-current="page"][aria-label="Page 1"]') do
                1
              end
            end
            assert_select('li.govuk-pagination__item') do
              assert_select('a.govuk-link.govuk-pagination__link[aria-label="Page 2"]') do
                2
              end
            end
          end
        end

        test 'rendering govuk pagination previous page link' do
          render_pagination(page: 2)

          assert_select('nav.govuk-pagination') do
            assert_select('div.govuk-pagination__prev', count: 1) do
              assert_select('a.govuk-link.govuk-pagination__link') do
                assert_select('svg.govuk-pagination__icon.govuk-pagination__icon--prev')
                assert_select('span.govuk-pagination__link-title', html: <<~HTML.squish)
                  Previous<span class="govuk-visually-hidden">page</span>
                HTML
              end
            end
          end
        end

        test 'rendering govuk pagination has no previous page link on first page' do
          assert_no_pagination_link('prev', page: 1)
        end

        test 'rendering govuk pagination next page link' do
          render_pagination(page: 1)

          assert_select('nav.govuk-pagination') do
            assert_select('div.govuk-pagination__next', count: 1) do
              assert_select('a.govuk-link.govuk-pagination__link') do
                assert_select('span.govuk-pagination__link-title', html: <<~HTML.squish)
                  Next<span class="govuk-visually-hidden">page</span>
                HTML
                assert_select('svg.govuk-pagination__icon.govuk-pagination__icon--next')
              end
            end
          end
        end

        test 'rendering govuk pagination has no next page link on last page' do
          assert_no_pagination_link('next', page: 2)
        end

        test 'rendering govuk pagination gap as an ellipses list item inside the list' do
          # Enough pages to force will_paginate to render a gap
          render_pagination(page: 1, count: 25)

          assert_select('nav.govuk-pagination') do
            assert_select('ul.govuk-pagination__list') do
              # The gap must be a list item, not a bare <span class="gap">
              assert_select('li.govuk-pagination__item.govuk-pagination__item--ellipses', count: 1)
              assert_select('span.gap', count: 0)
            end
          end
        end

        private

        def assert_no_pagination_link(direction, page:)
          render_pagination(page: page)

          assert_select('nav.govuk-pagination') do
            assert_select("div.govuk-pagination__#{direction}", count: 0)
          end
        end
      end
    end
  end
end
