require 'test_helper'
require_relative '../../govuk/components/grid_test'

module DesignSystem
  module Nhsuk
    module Components
      # Runs the govuk grid tests against the nhsuk brand
      class GridTest < DesignSystem::Govuk::Components::GridTest
        def setup
          @brand = 'nhsuk'
          @controller.stubs(:brand).returns(@brand)
        end
      end
    end
  end
end
