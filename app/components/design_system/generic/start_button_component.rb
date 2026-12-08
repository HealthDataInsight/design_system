module DesignSystem
  module Generic
    # The "start a service" CTA. GOV.UK defined the pattern and NHS adopted it
    # unchanged — both brands ship identical markup with only the brand-derived
    # CSS prefix differing, so the implementation lives here.
    class StartButtonComponent < DesignSystem::BaseComponent
      def initialize(text, href, options = {})
        super()
        @text = text
        # Caller classes are added to ours; our own href, role and data-module always win.
        @options = css_class_options_merge(options, ["#{brand}-button", "#{brand}-button--start"]).
                   merge(href:, role: 'button', draggable: 'false', 'data-module': "#{brand}-button")
      end

      attr_reader :text, :options

      def href = options[:href]
    end
  end
end
