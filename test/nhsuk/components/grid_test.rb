require 'test_helper'

module DesignSystem
  module Nhsuk
    module Components
      # This tests the nhsuk grid component
      class GridTest < ActionView::TestCase
        include DesignSystemHelper
        include SharedGridTests

        setup do
          @brand = 'nhsuk'
          @controller.stubs(:brand).returns(@brand)
        end
      end
    end
  end
end
