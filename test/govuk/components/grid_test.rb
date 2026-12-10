require 'test_helper'

module DesignSystem
  module Govuk
    module Components
      # This tests the govuk grid component
      class GridTest < ActionView::TestCase
        include DesignSystemHelper
        include SharedGridTests

        setup do
          @brand = 'govuk'
          @controller.stubs(:brand).returns(@brand)
        end
      end
    end
  end
end
