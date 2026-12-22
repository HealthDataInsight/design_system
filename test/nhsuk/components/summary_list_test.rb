require 'test_helper'
require_relative '../../govuk/components/summary_list_test'

module DesignSystem
  module Nhsuk
    module Components
      # Runs the govuk summary list tests against the nhsuk brand
      class SummaryListTest < DesignSystem::Govuk::Components::SummaryListTest
        def setup
          @brand = 'nhsuk'
          @visually_hidden_class = 'nhsuk-u-visually-hidden'
          @width_class = 'nhsuk-u-width'
          @controller.stubs(:brand).returns(@brand)
        end
      end
    end
  end
end
