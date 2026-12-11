require 'test_helper'

# The form builders used to write their brand into GOVUKDesignSystemFormBuilder's
# process-global config on every instantiation, and the gem's elements read it
# back from there while the form rendered. Two forms for different brands built
# in the same process (e.g. concurrent requests on a threaded server) could then
# emit each other's CSS class prefixes. These tests pin that each form uses its
# own builder's brand and leaves the shared config alone.
class FormBuilderBrandIsolationTest < ActionView::TestCase
  BUILDERS = {
    'govuk' => DesignSystem::Govuk::FormBuilder,
    'nhsuk' => DesignSystem::Nhsuk::FormBuilder
  }.freeze

  def render_form(brand, &)
    form_with(model: assistants(:one), builder: BUILDERS.fetch(brand), &)
  end

  def text_field_with_hidden_label(form)
    form.ds_text_field(:title, label: { text: 'Title', hidden: true })
  end

  def class_names(html)
    Nokogiri::HTML::DocumentFragment.parse(html).css('[class]').flat_map { |node| node['class'].split }
  end

  def assert_only_brand(brand, html)
    other = (BUILDERS.keys - [brand]).first
    classes = class_names(html)

    assert_includes classes, "#{brand}-input"
    assert_includes classes, "#{brand}-form-group"
    assert(classes.none? { |name| name.start_with?("#{other}-") },
           "#{brand} form rendered #{other} classes: #{classes.grep(/\A#{other}-/).inspect}")
  end

  test 'building a form does not change the gem-wide brand' do
    before = GOVUKDesignSystemFormBuilder.config.brand

    render_form('nhsuk') { |f| text_field_with_hidden_label(f) }

    assert_equal before, GOVUKDesignSystemFormBuilder.config.brand
  end

  test 'a form keeps its brand when another brand is built while it renders' do
    nhsuk_html = nil

    govuk_html = render_form('govuk') do |f|
      # Interleave deterministically: build an NHS form part-way through the
      # GOV.UK form's block, then render the GOV.UK fields afterwards.
      nhsuk_html = render_form('nhsuk') { |nf| text_field_with_hidden_label(nf) }
      text_field_with_hidden_label(f)
    end

    assert_only_brand('govuk', govuk_html)
    assert_only_brand('nhsuk', nhsuk_html)
    assert_includes class_names(govuk_html), 'govuk-visually-hidden'
    assert_includes class_names(nhsuk_html), 'nhsuk-u-visually-hidden'
  end

  test 'forms for different brands rendered on concurrent threads keep their own prefixes' do
    results = Queue.new
    model = assistants(:one)

    threads = BUILDERS.keys.flat_map do |brand|
      Array.new(4) do
        Thread.new do
          10.times do
            form = BUILDERS.fetch(brand).new(:assistant, model, self, {})
            Thread.pass
            results << [brand, text_field_with_hidden_label(form).to_s]
          end
        end
      end
    end
    threads.each(&:join)

    assert_equal 80, results.size
    results.size.times do
      brand, html = results.pop
      assert_only_brand(brand, html)
    end
  end
end
