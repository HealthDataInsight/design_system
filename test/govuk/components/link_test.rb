# frozen_string_literal: true

require 'test_helper'

module DesignSystem
  module Govuk
    module Components
      # This tests the govuk link component
      class LinkTest < ActionView::TestCase
        include DesignSystemHelper

        setup do
          @controller.stubs(:brand).returns('govuk')
          @assistant = assistants(:one)
        end

        test 'rendering govuk link' do
          @output_buffer = ds_link_to(@assistant)

          assert_select('a.govuk-link', href: assistant_path(@assistant))
        end

        test 'rendering govuk button link' do
          @output_buffer = ds_link_to('All assistants', assistants_path, type: :button)

          assert_select('a.govuk-button', href: assistants_path)
        end

        test 'rendering govuk button link with options' do
          @output_buffer = ds_link_to('Edit assistants', edit_assistant_path(@assistant), method: :patch, type: :secondary_button)

          assert_select('a.govuk-button.govuk-button--secondary', href: edit_assistant_path(@assistant))
        end

        test 'rendering govuk button link with url and block' do
          @output_buffer = ds_link_to('https://example.com', type: :reverse_button) do
            content_tag(:span, 'Show assistant')
          end

          assert_select('a.govuk-button.govuk-button--inverse', href: 'https://example.com') do
            assert_select('span', text: 'Show assistant')
          end
        end

        test 'rendering govuk button link with active record model and block' do
          @output_buffer = ds_link_to @assistant, type: :warning_button do
            content_tag(:span, 'Show assistant')
          end

          assert_select('a.govuk-button.govuk-button--warning', href: 'https://example.com') do
            assert_select('span', text: 'Show assistant')
          end
        end

        test 'rendering govuk links keeps caller classes alongside link classes' do
          @output_buffer = ds_link_to('All assistants', assistants_path, class: 'app-link')

          assert_select('a[class="govuk-link app-link"]', href: assistants_path)
        end

        test 'rendering govuk button link with string keys keeps caller classes' do
          @output_buffer = ds_link_to('All assistants', assistants_path, 'class' => 'app-button', 'type' => :button)

          assert_select('a[class="govuk-button app-button"]:not([type])', href: assistants_path)
        end

        test 'rendering govuk link with block keeps caller classes' do
          @output_buffer = ds_link_to('https://example.com', class: 'app-link') do
            content_tag(:span, 'Example')
          end

          assert_select('a[class="govuk-link app-link"]', href: 'https://example.com')
        end
      end
    end
  end
end
