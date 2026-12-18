require 'govuk_design_system_formbuilder'

module DesignSystem
  # Module namespace containing all the form builders
  module Govuk
    # The Govuk version of the form builder
    class FormBuilder < DesignSystem::Generic::FormBuilder
      include GOVUKDesignSystemFormBuilder::Builder

      def initialize(object_name, object, template, options)
        object_name = object_name.to_s if object_name.is_a?(Symbol)
        super
      end

      delegate :brand, to: :class

      # A per-builder copy of the gem's process-wide configuration, so this
      # builder's brand never leaks into (or from) forms of another brand.
      def config
        @config ||= GOVUKDesignSystemFormBuilder.config.inheritable_copy.tap { |copy| copy.brand = brand }
      end

      # The gem hardcodes govuk- for the checkbox divider, so build both with this builder's brand.
      def ds_check_box_divider(text = config.default_check_box_divider_text)
        @template.tag.div(text, class: "#{brand}-checkboxes__divider")
      end

      def ds_radio_divider(text = config.default_radio_divider_text)
        @template.tag.div(text, class: "#{brand}-radios__divider")
      end

      # Same interface as ActionView::Helpers::FormHelper.check_box, but with label automatically added.
      def ds_check_box(method, options = {}, checked_value = '1', unchecked_value = '0')
        value = checked_value == '1' ? true : checked_value
        unchecked_value = false if unchecked_value == '0'

        # First try to find a custom translation for this specific value
        # If no custom translation provided, fall back to the default value
        custom_translation = translated_label_for_value(method, value)
        label = if custom_translation.include?('Translation missing')
                  optional_label(value, options)
                else
                  optional_label(value, options, custom_translation)
                end

        hint = options.delete(:hint)
        hint = { text: hint } if hint

        # link_errors [Boolean] controls whether this radio button should be linked to from {#govuk_error_summary}
        # exclusive [Boolean] sets the checkbox so that when checked none of its siblings can be too. Usually
        #   used for the 'None of these apply to me' option found beneath a {#govuk_check_box_divider}.
        govuk_check_box(method, value, unchecked_value, hint:, label:, link_errors: false, multiple: true,
                                                        exclusive: false, **options)
      end

      def ds_check_boxes_fieldset(method, options = {}, &)
        legend = optional_legend(method, options)
        hint = options.delete(:hint)
        hint = { text: hint } if hint

        # multiple [Boolean] controls whether the check box is part of a collection or represents a single attribute
        govuk_check_boxes_fieldset(method,
                                   legend:, caption: {}, hint:, small: false, form_group: {}, multiple: true, **options, &)
      end

      # Same interface as ActionView::Helpers::FormOptionsHelper.collection_check_boxes, but with legend automatically added.
      def ds_collection_check_boxes(method, collection, value_method, text_method, options = {}, html_options = {},
                                    &)
        legend = optional_legend(method, options)
        hint = options.delete(:hint)
        hint = { text: hint } if hint
        hint_method = options.delete(:hint_method)
        caption = options.delete(:caption) || {}
        form_group = options.delete(:form_group) || {}
        # A block default, not ||, so an explicit include_hidden: false is honoured
        include_hidden = options.delete(:include_hidden) { config.default_collection_check_boxes_include_hidden }

        govuk_collection_check_boxes(method, collection, value_method, text_method, hint_method, hint:, legend:,
                                                                                                 caption:, small: false, form_group:, include_hidden:, **html_options, &)
      end

      # Same interface as ActionView::Helpers::FormOptionsHelper.collection_radio_buttons, but with legend automatically added.
      def ds_collection_radio_buttons(method, collection, value_method, text_method, options = {}, html_options = {}, &)
        hint = options.delete(:hint)
        hint = { text: hint } if hint
        hint_method = options.delete(:hint_method)
        bold_labels = options.delete(:bold_labels)
        caption = options.delete(:caption) || {}
        form_group = options.delete(:form_group) || {}
        include_hidden = options.delete(:include_hidden) { config.default_collection_radio_buttons_include_hidden }
        legend = optional_legend(method, options)

        # value_method [Symbol, Proc] The method called against each member of the collection to provide the value.
        #   When a +Proc+ is provided it must take a single argument that is a single member of the collection
        # text_method [Symbol, Proc, nil] The method called against each member of the collection to provide the label text.
        #   When a +Proc+ is provided it must take a single argument that is a single member of the collection.
        #   When a +nil+ value is provided the label text will be retrieved from the locale.
        # hint_method [Symbol, Proc, nil] The method called against each member of the collection to provide the hint text.
        #   When a +Proc+ is provided it must take a single argument that is a single member of the collection.
        #   When a +nil+ value is provided the hint text will be retrieved from the locale. This is the default and param can be omitted.
        # legend [NilClass,Hash,Proc] options for configuring the legend. Legend will be omitted if +nil+.
        # inline [Boolean] controls whether the radio buttons are displayed inline or not
        # small [Boolean] controls whether small radio buttons are used instead of regular-sized ones
        # bold_labels [Boolean] controls whether the radio button labels are bold
        # include_hidden [Boolean] controls whether a hidden field is inserted to allow for empty submissions
        # legend text [String] the fieldset legend's text content
        # legend size [String] the size of the fieldset legend font, can be +xl+, +l+, +m+ or +s+
        # legend tag [Symbol,String] the tag used for the fieldset's header, defaults to +h1+.
        # legend hidden [Boolean] control the visibility of the legend. Hidden legends will still be read by screenreaders
        # legend kwargs [Hash] additional arguments are applied as attributes on the +legend+ element
        govuk_collection_radio_buttons(method, collection, value_method, text_method, hint_method:, hint:, legend:,
                                                                                      caption:, inline: false, small: false, bold_labels:, include_hidden:, form_group:, **html_options, &)
      end

      # Same interface as  ActionView::Helpers::FormOptionsHelper.collection_select, but with label automatically added.
      # label, hint, caption and form_group should be provided as options rather than html_options
      def ds_collection_select(method, collection, value_method, text_method, options = {}, html_options = {})
        label = optional_label(method, options)

        hint = options.delete(:hint)
        hint = { text: hint } if hint

        # attribute_name [Symbol] The name of the attribute
        # collection [Enumerable<Object>] Options to be added to the +select+ element
        # value_method [Symbol] The method called against each member of the collection to provide the value
        # text_method [Symbol] The method called against each member of the collection to provide the text
        # options (rails_options) [Hash] Options hash passed through to Rails' +collection_select+ helper
        govuk_collection_select(method, collection, value_method, text_method, options:, hint:, label:,
                                                                               caption: {}, form_group: {}, **html_options)
      end

      # Same interface as ActionView::Helpers::FormHelper.date_field, but with label automatically added.
      def ds_date_field(method, options = {})
        legend = optional_legend(method, options)
        hint = options.delete(:hint)
        hint = { text: hint } if hint

        # omit_day [Boolean] do not render a day input, only capture month and year
        # maxlength_enabled [Boolean] adds maxlength attribute to day, month and year inputs (2, 2, and 4, respectively)
        # segments [Hash] allows Rails' multiparameter attributes to be overridden on a field-by-field basis. Hash must
        #   contain +day:+, +month:+ and +year:+ keys. Defaults to the default value set in the +default_date_segments+ setting in {GOVUKDesignSystemFormBuilder.DEFAULTS}
        # date_of_birth [Boolean] if +true+ {https://developer.mozilla.org/en-US/docs/Web/HTML/Attributes/autocomplete#Values birth date auto completion attributes}
        #   will be added to the inputs
        govuk_date_field(method, hint:, legend:, caption: {}, date_of_birth: false, omit_day: false,
                                 maxlength_enabled: false, segments: config.default_date_segments, form_group: {}, **options)
      end

      # Same interface as ActionView::Helpers::FormHelper.email_field, but with label automatically added.
      def ds_email_field(method, options = {})
        label = optional_label(method, options)
        hint = options.delete(:hint)
        hint = { text: hint } if hint

        govuk_email_field(method, hint:, label:, caption: {}, width: nil, extra_letter_spacing: false, form_group: {},
                                  prefix_text: nil, suffix_text: nil, **options)
      end

      def ds_error_summary(title = nil, options = nil)
        title, options = separate_content_or_options(title, options)
        title ||= I18n.t('activerecord.errors.title')

        # title [String] the error summary heading
        # link_base_errors_to [Symbol,String] set the field that errors on +:base+ are linked
        #   to, as there won't be a field representing the object base.
        # order [Array<Symbol>] the attribute order in which error messages are displayed. Ordered
        #   attributes will appear first and unordered ones will be last, sorted in the default manner (in
        #   which they were defined on the model).
        # kwargs [Hash] kwargs additional arguments are applied as attributes to the error summary +div+ element
        # block [Block] arbitrary HTML that will be rendered between title and error message list
        # presenter [Class,Object] the class or object that is responsible for formatting a list of error
        #   messages that will be rendered in the summary.
        govuk_error_summary(title, presenter: config.default_error_summary_presenter, link_base_errors_to: nil,
                                   order: nil, **options)
      end

      # Same interface as ActionView::Helpers::FormHelper.field_set_tag, but with legend and fieldset tags automatically added.
      def ds_field_set_tag(legend = nil, options = nil, &)
        options ||= {}
        legend_options = options.delete(:legend) || {}
        custom_translation = I18n.t('helpers.fieldset.legend')
        legend = { text: legend || custom_translation }.merge(legend_options)

        govuk_fieldset(legend:, caption: {}, described_by: nil, **options, &)
      end

      # Same interface as ActionView::Helpers::FormHelper.file_field, but with label automatically added
      def ds_file_field(method, options = {})
        label = optional_label(method, options)
        hint = options.delete(:hint)
        hint = { text: hint } if hint

        # javascript [Boolean] Configures whether to add HTML for the javascript-enhanced version of the component
        govuk_file_field(method, label:, caption: {}, hint:, form_group: {}, javascript: false, **options)
      end

      # Same interface as ActionView::Helpers::FormHelper.hidden_field, but with label automatically added and takes a show_text option
      def ds_hidden_field(method, options = {})
        options[:class] = Array(options[:class])
        options[:class] << visually_hidden_class

        label_hash = options.delete(:label) || {}
        label = ds_label(method, label_hash)
        show_text = options.delete(:show_text)

        content_tag(:div, class: "#{brand}-form-group") do
          components = []
          components << label if label
          components << hidden_field(method, **options)
          components << content_tag(:span, show_text, class: "#{brand}-body-m") if show_text

          safe_join(components)
        end
      end

      # Same interface as ActionView::Helpers::FormHelper.label
      def ds_label(method, content_or_options = nil, options = nil, &)
        content, options = separate_content_or_options(content_or_options, options)
        text = content || translated_label(method)

        # size [String] the size of the label font, can be +xl+, +l+, +m+, +s+ or nil
        # tag [Symbol,String] the label's wrapper tag, intended to allow labels to act as page headings
        # hidden [Boolean] control the visability of the label. Hidden labels will stil be read by screenreaders
        # kwargs [Hash] additional arguments are applied as attributes on the +label+ element
        govuk_label(method, text:, size: nil, hidden: false, tag: nil, caption: nil, **options)
      end

      # Same interface as ActionView::Helpers::FormHelper.number_field, but with label automatically added.
      def ds_number_field(method, options = {})
        label = optional_label(method, options)
        hint = options.delete(:hint)
        hint = { text: hint } if hint

        govuk_number_field(method, hint:, label:, caption: {}, width: nil, extra_letter_spacing: false, form_group: {},
                                   prefix_text: nil, suffix_text: nil, **options)
      end

      # Same interface as ActionView::Helpers::FormHelper.password_field, but with label automatically added.
      def ds_password_field(method, options = {})
        label = optional_label(method, options)
        hint = options.delete(:hint)
        hint = { text: hint } if hint

        # caption [Hash] configures or sets the caption content which is inserted above the label
        # caption text [String] the caption text
        # caption size [String] the size of the caption, can be +xl+, +l+ or +m+. Defaults to +m+
        # caption kwargs [Hash] additional arguments are applied as attributes on the caption +span+ element
        # kwargs [Hash] kwargs additional arguments are applied as attributes to the +input+ element
        # form_group [Hash] configures the form group
        # form_group kwargs [Hash] additional attributes added to the form group
        # show_password_text [String] button text when the password is hidden. Defaults to "Show"
        # hide_password_text [String] button text when the password is shown. Defaults to "Hide"
        # show_password_aria_label_text [String] button text exposed to assistive technologies, like screen readers,
        # when the password is hidden. Defaults to "Show password"
        # hide_password_aria_label_text [String] button text exposed to assistive technologies, like screen readers,
        # when the password is visible. Defaults to "Hide password"
        # password_shown_announcement_text [String] Announcement made to screen reader users when their password has
        # become visible in plain text. Defaults to "Your password is visible"
        # password_hidden_announcement_text [String] Announcement made to screen reader users when their password has
        # been obscured and is not visible. Defaults to "Your password is hidden"
        govuk_password_field(method, hint:, label:, caption: {}, form_group: {}, show_password_text: nil,
                                     hide_password_text: nil, show_password_aria_label_text: nil,
                                     hide_password_aria_label_text: nil, password_shown_announcement_text: nil,
                                     password_hidden_announcement_text: nil, **options)
      end

      # Same interface as ActionView::Helpers::FormHelper.phone_field, but with label automatically added.
      def ds_phone_field(method, options = {})
        label = optional_label(method, options)
        hint = options.delete(:hint)
        hint = { text: hint } if hint

        govuk_phone_field(method, hint:, label:, caption: {}, width: nil, extra_letter_spacing: false, form_group: {},
                                  prefix_text: nil, suffix_text: nil, **options)
      end

      # Same interface as ActionView::Helpers::FormHelper.radio_button, but with label automatically added.
      def ds_radio_button(method, tag_value, options = {})
        label = optional_label(tag_value, options)
        hint = options.delete(:hint)
        hint = { text: hint } if hint

        govuk_radio_button(method, tag_value, hint:, label:, link_errors: false, **options)
      end

      def ds_radio_buttons_fieldset(method, options = {}, &)
        legend = optional_legend(method, options)
        hint = options.delete(:hint)
        hint = { text: hint } if hint

        govuk_radio_buttons_fieldset(method,
                                     hint:, legend:, caption: {}, inline: false, small: false, form_group: {}, **options, &)
      end

      # Same interface as ActionView::Helpers::FormOptionsHelper.select, but with label automatically added.
      # label, hint, caption and form_group should be provided as options rather than html_options
      def ds_select(method, choices = nil, options = {}, html_options = {}, &)
        choices, options, html_options = separate_choices_or_options(choices, options, html_options)

        label = optional_label(method, options)
        hint = options.delete(:hint)
        hint = { text: hint } if hint

        # choices [Array,Hash] The +option+ values, usually provided via
        #   the +options_for_select+ or +grouped_options_for_select+ helpers.
        # if it's not specified, an empty select element will be created
        # example: form.ds_select :department_id, { options }
        govuk_select(method, choices, options:, label:, hint:, form_group: {}, caption: {}, **html_options, &)
      end

      # Same interface as ActionView::Helpers::FormBuiler.submit, but with label automatically added.
      def ds_submit(value = nil, **options)
        # text [String,Proc] the button text. When a +Proc+ is provided its contents will be rendered within the button element
        # type [Symbol] the type of submit button, can be :secondary, :warning. The button is a primary button if unspecified
        # inverse [Boolean] inverts the colours of the button. Note this isn't yet part of the design system.
        # prevent_double_click [Boolean] adds JavaScript to safeguard the
        #   form from being submitted more than once
        # validate [Boolean] adds the formnovalidate to the submit button when true, this disables all
        #   client-side validation provided by the browser. This is to provide a more consistent and accessible user
        #   experience
        # disabled [Boolean] makes the button disabled when true
        # kwargs [Hash] kwargs additional arguments are applied as attributes to the +button+ element
        # block [Block] When content is passed in via a block the submit element and the block content will
        #   be wrapped in a +<div class="govuk-button-group">+ which will space the buttons and links within
        #   evenly.
        type = options.delete(:type)
        warning = type == :warning
        secondary = type == :secondary

        govuk_submit(text = value || config.default_submit_button_text, warning:, secondary:, inverse: false, prevent_double_click: true,
                                                                        validate: config.default_submit_validate, disabled: false, **options)
      end

      # Same interface as ActionView::Helpers::FormHelper.text_area, but with label automatically added.
      def ds_text_area(method, options = {})
        label = optional_label(method, options)
        hint = options.delete(:hint)
        hint = { text: hint } if hint

        # max_words [Integer] adds the GOV.UK max word count
        # max_chars [Integer] adds the GOV.UK max characters count
        # threshold [Integer] only show the +max_words+ and +max_chars+ warnings once a threshold (percentage) is reached
        # rows [Integer] sets the initial number of rows
        govuk_text_area(method, hint:, label:, caption: {}, max_words: nil, max_chars: nil, rows: 5, threshold: nil,
                                form_group: {}, **options)
      end

      # Same interface as ActionView::Helpers::FormHelper.text_field, but with label automatically added.
      def ds_text_field(method, options = {})
        label = optional_label(method, options)
        hint = options.delete(:hint)
        hint = { text: hint } if hint

        # width [Integer,String] sets the width of the input, can be +2+, +3+ +4+, +5+, +10+ or +20+ characters
        #   or +one-quarter+, +one-third+, +one-half+, +two-thirds+ or +full+ width of the container
        # extra_letter_spacing [Boolean] when true adds space between characters to increase the readability of
        #   sequences of letters and numbers. Defaults to +false+.
        # caption [Hash] configures or sets the caption content which is inserted above the label
        # caption text [String] the caption text
        # caption size [String] the size of the caption, can be +xl+, +l+ or +m+. Defaults to +m+
        # caption kwargs [Hash] additional arguments are applied as attributes on the caption +span+ element
        # form_group [Hash] configures the form group
        # form_group kwargs [Hash] additional attributes added to the form group
        # prefix_text [String] the text placed before the input. No prefix will be added if left +nil+
        # suffix_text [String] the text placed after the input. No suffix will be added if left +nil+
        # block [Block] arbitrary HTML that will be rendered between the hint and the input
        govuk_text_field(method, hint:, label:, caption: {}, width: nil, extra_letter_spacing: false,
                                 form_group: {}, prefix_text: nil, suffix_text: nil, **options)
      end

      # Same interface as ActionView::Helpers::FormHelper.url_field, but with label automatically added.
      def ds_url_field(method, options = {})
        label = optional_label(method, options)
        hint = options.delete(:hint)
        hint = { text: hint } if hint

        govuk_url_field(method, hint:, label:, caption: {}, width: nil, extra_letter_spacing: false, form_group: {},
                                prefix_text: nil, suffix_text: nil, **options)
      end

      private

      def visually_hidden_class
        "#{brand}-visually-hidden"
      end

      def optional_label(method_or_value, options, fallback_text = nil)
        # We want to fallback to the default label text if no custom text is provided
        label_or_legend_content(method_or_value, options, :label, fallback_text)
      end

      def optional_legend(method_or_value, options, fallback_text = nil)
        # We want to fallback to the default legend text if no custom text is provided
        label_or_legend_content(method_or_value, options, :legend, fallback_text)
      end

      # This helper generates label or legend content
      def label_or_legend_content(method_or_value, options, key, fallback_text = nil)
        default_content = { size: nil, text: fallback_text || translated_label(method_or_value) }
        custom_content = options.delete(key) || {}
        content = default_content.merge(custom_content)
        content[:text] ||= default_content[:text]
        content
      end

      def translated_label(method)
        # We need to retrieve the label translation in the same way as Tags::Label
        content ||= ActionView::Helpers::Tags::Translator
                    .new(object, object_name, method, scope: 'helpers.label')
                    .translate
        content || method.humanize
      end

      def translated_label_for_value(method, value)
        # This method is used to translate the label for a given value
        # Example: assign an alternative name for checkbox items via
        # `helpers.options.<model>.<method>.<value>`.
        method_and_value = "#{method}.#{value}"
        translation = ActionView::Helpers::Tags::Translator
                      .new(object, object_name, method_and_value, scope: 'helpers.options')
                      .translate

        # When no translation exists, ActionView's Translator falls back to
        # `human_attribute_name`, whose output for dotted values differs between
        # Rails versions (e.g. Rails 7.2+ returns "Role/made up..." for values
        # ending in a dot). Recompute that exact fallback and, when the Translator
        # returned it, use the literal value instead of the mangled humanization.
        if translation.blank? || translation == human_attribute_name_fallback(method_and_value)
          value.to_s
        else
          translation
        end
      end

      def human_attribute_name_fallback(method_and_value)
        model = object.respond_to?(:to_model) ? object.to_model : nil
        return unless model && model.class.respond_to?(:human_attribute_name)

        model.class.human_attribute_name(method_and_value)
      end

      # GOVUKDesignSystemFormBuilder::Base field_id method
      def govuk_field_id(method, link_errors: false)
        GOVUKDesignSystemFormBuilder::Base.new(self, object_name, method).field_id(link_errors:)
      end

      # GOVUKDesignSystemFormBuilder::Base has_errors? method
      def has_errors?(method = nil)
        object.respond_to?(:errors) &&
          object.errors.any? &&
          object.errors.messages[method].present?
      end
    end
  end
end
