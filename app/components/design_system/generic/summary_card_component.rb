module DesignSystem
  module Generic
    # Card that groups a titled summary list (or any content) with optional
    # actions, rendered by ds_summary_card. The GOV.UK brand renders a
    # summary-card variant via its own subclass and template.
    #
    # Each action is a hash of { text:, href:, hidden_text: }, where
    # hidden_text is appended in a visually hidden span to give the link an
    # accessible, unambiguous name (e.g. " (Karen Francis)").
    class SummaryCardComponent < DesignSystem::BaseComponent
      include DesignSystemHelper

      # DesignSystemHelper#brand reads the controller; take the brand from this
      # component's class, like every other component.
      define_method(:brand, DesignSystem::BrandDerivable.instance_method(:brand))

      def initialize(title:, actions: [], heading_level: 2)
        super()
        @title = title
        @actions = Array(actions)
        @heading_level = heading_level
      end

      attr_reader :title, :actions, :heading_level

      def render_action(action)
        link_to(action[:href] || '#', class: "#{brand}-link") do
          safe_join([action[:text], render_hidden_text(action[:hidden_text])])
        end
      end

      private

      def render_hidden_text(hidden_text)
        return '' if hidden_text.blank?

        content_tag(:span, hidden_text, class: visually_hidden_class)
      end

      def visually_hidden_class
        "#{brand}-u-visually-hidden"
      end
    end
  end
end
