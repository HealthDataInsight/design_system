# frozen_string_literal: true

module DesignSystem
  module Components
    # Collects the fixed page elements declared via `ds_fixed_elements`
    # (backlink, breadcrumbs, main heading, lead paragraph and form).
    # Returned when the helper is called without a block so callers can
    # configure it and call `render` themselves; with a block the helper
    # yields this collector then calls `render`.
    #
    # The per-brand FixedElementsComponent turns the collected data into
    # markup. Backlink/breadcrumbs use content_for on the view context
    # (not inside the component, whose content_for uses a separate flow).
    class FixedElements
      attr_reader :breadcrumbs, :main_heading_config, :lead_paragraph_content, :form_object

      delegate :brand, to: :@view_context

      def initialize(view_context)
        @view_context = view_context
        @breadcrumbs = []
      end

      # Reader and writer in one, as a separate attr_reader would be overwritten:
      # `backlink` returns it, `backlink(label, path)` sets it.
      def backlink(*args)
        return @backlink if args.empty?
        raise ArgumentError, "wrong number of arguments (given #{args.size}, expected 0 or 2)" unless args.size == 2

        label, path = args
        @backlink = { label: label || 'Back', path: }
      end

      def breadcrumb(label, path)
        @breadcrumbs << { label:, path: }
      end

      def main_heading(text, caption: nil)
        @main_heading_config = { text:, caption: }
      end

      def lead_paragraph(text = nil, &block)
        # Tracked on the view context: each ds_fixed_elements call builds a new collector.
        if @view_context.instance_variable_get(:@ds_lead_paragraph_used)
          raise ArgumentError, 'Lead paragraph can only be used once per page'
        end

        @view_context.instance_variable_set(:@ds_lead_paragraph_used, true)
        @lead_paragraph_content = block ? @view_context.capture(&block) : text
      end

      def form(object)
        @form_object = object
      end

      def render
        # Also check the page flow, so a backlink and breadcrumbs from separate collectors are caught.
        if (@backlink.present? || @view_context.content_for?(:backlink)) &&
           (@breadcrumbs.present? || @view_context.content_for?(:breadcrumbs))
          raise ArgumentError, 'Cannot use both backlink and breadcrumbs'
        end

        assign_slots
        render_component(:fixed_elements, fixed_elements: self)
      end

      private

      def assign_slots
        # flush: true so rendering again replaces, rather than appends to, the slot.
        if @breadcrumbs.any?
          @view_context.content_for(:breadcrumbs, flush: true) { render_component(:breadcrumbs, breadcrumbs:) }
        end

        return if @backlink.blank?

        @view_context.content_for(:backlink, flush: true) do
          @view_context.link_to(@backlink[:label], @backlink[:path], class: "#{brand}-back-link")
        end
      end

      def render_component(name, **kwargs)
        @view_context.render DesignSystem::Registry.component(brand, name).new(**kwargs)
      end
    end
  end
end
