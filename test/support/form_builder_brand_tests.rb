# Form builder tests that every brand shares. Including tests set @brand, @builder and @visually_hidden_class.
module FormBuilderBrandTests
  extend ActiveSupport::Concern

  included do
    test 'Registry.form_builder returns the brand form builder' do
      assert_equal @builder, DesignSystem::Registry.form_builder(@brand)
    end

    test 'ds_hidden_field' do
      @output_buffer = ds_form_with(model: assistants(:one), builder: @builder) do |f|
        f.ds_hidden_field(:title, value: assistants(:one).title, show_text: 'Show text')
      end

      assert_select('form') do
        assert_select("div.#{@brand}-form-group") do
          assert_label :title, nil, 'Title'
          assert_select("input[class='#{@visually_hidden_class}'][type='hidden'][value='Lorem ipsum dolor sit amet']")
          assert_select("span.#{@brand}-body-m", 'Show text')
        end
      end
    end

    test 'ds_hidden_field with options' do
      @output_buffer = ds_form_with(model: assistants(:one), builder: @builder) do |f|
        f.ds_hidden_field(:title, value: assistants(:one).title, show_text: 'Show text', class: 'geoff', 'data-foo': 'bar')
      end

      assert_select('form') do
        assert_select("div.#{@brand}-form-group") do
          assert_label :title, nil, 'Title'
          assert_select("input[class='geoff #{@visually_hidden_class}'][type='hidden'][value='Lorem ipsum dolor sit amet'][data-foo=bar]")
          assert_select("span.#{@brand}-body-m", 'Show text')
        end
      end
    end

    test 'ds_collection_check_boxes include_hidden' do
      [[{}, 1], [{ include_hidden: true }, 1], [{ include_hidden: false }, 0]].each do |options, count|
        @output_buffer = ActionView::OutputBuffer.new
        @output_buffer = ds_form_with(model: assistants(:one), builder: @builder) do |f|
          f.ds_collection_check_boxes(:desired_filling, Assistant::FILLINGS, :id, :title, options)
        end

        assert_select("input[type=hidden][name='assistant[desired_filling][]'][value='']", count:)
      end
    end

    test 'ds_collection_radio_buttons include_hidden' do
      [[{}, 1], [{ include_hidden: true }, 1], [{ include_hidden: false }, 0]].each do |options, count|
        @output_buffer = ActionView::OutputBuffer.new
        @output_buffer = ds_form_with(model: assistants(:one), builder: @builder) do |f|
          f.ds_collection_radio_buttons(:colour, Assistant::COLOURS, :id, :title, options)
        end

        assert_select("input[type=hidden][name='assistant[colour]'][value='']", count:)
      end
    end

    test 'ds_check_box_divider and ds_radio_divider' do
      @output_buffer = ds_form_with(model: assistants(:one), builder: @builder) do |f|
        f.ds_check_box_divider + f.ds_radio_divider('either')
      end

      assert_select("div.#{@brand}-checkboxes__divider", 'or')
      assert_select("div.#{@brand}-radios__divider", 'either')
    end

    test 'label hidden' do
      @output_buffer = ds_form_with(model: assistants(:one), builder: @builder) do |f|
        f.ds_select(:department_id, options_for_select(Department.all.map { |department| [department.title, department.id] }), label: { hidden: true })
      end

      assert_select("label.#{@brand}-label span.#{@visually_hidden_class}", text: 'What is your department?')
    end

    test 'legend hidden' do
      @output_buffer = ds_form_with(model: assistants(:one), builder: @builder) do |f|
        f.ds_date_field(:date_of_birth, hint: 'Demo for ds_date_field', date_of_birth: true, legend: { text: 'Find me', size: nil, hidden: true })
      end

      assert_select("legend.#{@brand}-fieldset__legend.#{@visually_hidden_class}", text: 'Find me')
    end
  end
end
