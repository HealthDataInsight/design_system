require 'test_helper'

module DesignSystem
  module Generic
    module Builders
      # This tests the brand-agnostic parts of the generic pagination renderer
      class PaginationRendererTest < ActiveSupport::TestCase
        test 'icons use only the inheriting brand in their CSS classes' do
          renderer = Class.new(PaginationRenderer)
          renderer.define_singleton_method(:name) { 'DesignSystem::Otherbrand::Builders::PaginationRenderer' }
          instance = renderer.new(nil)

          assert_includes instance.send(:previous_icon), 'class="otherbrand-icon otherbrand-icon--arrow-left"'
          assert_includes instance.send(:next_icon), 'class="otherbrand-icon otherbrand-icon--arrow-right"'
        end
      end
    end
  end
end
