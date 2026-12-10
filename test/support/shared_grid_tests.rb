# Grid component tests shared by every brand. Including classes set @brand in setup.
module SharedGridTests
  extend ActiveSupport::Concern

  WIDTHS = {
    full: 'Full', one_half: 'One-half', one_third: 'One-third',
    two_thirds: 'Two-thirds', one_quarter: 'One-quarter', three_quarters: 'Three-quarters'
  }.freeze

  included do
    test 'should fail if width is not specified' do
      assert_raises(ArgumentError) do
        ds_grid do |grid|
          grid.add_column do
            'Test content'
          end
        end
      end
    end

    test 'should fail if given width is not supported' do
      error = assert_raises(ArgumentError) do
        ds_grid do |grid|
          grid.add_column(:nonsense_width) do
            'Test content'
          end
        end
      end
      assert_equal 'Unknown grid width: nonsense_width', error.message
    end

    WIDTHS.each do |width, label|
      test "#{label.downcase} width grid" do
        @output_buffer = ds_grid do |grid|
          grid.add_column(width) do
            content_tag(:p, "#{label} width content")
          end
        end
        assert_select "div.#{@brand}-grid-row" do
          assert_select "div.#{@brand}-grid-column-#{width.to_s.dasherize}" do
            assert_select 'p', text: "#{label} width content"
          end
        end
      end
    end

    test 'should render multiple columns' do
      @output_buffer = ds_grid do |grid|
        grid.add_column(:two_thirds) do
          content_tag(:p, 'Two thirds content')
        end
        grid.add_column(:one_third) do
          content_tag(:p, 'One third content')
        end
      end
      assert_select "div.#{@brand}-grid-row" do
        assert_select "div.#{@brand}-grid-column-two-thirds" do
          assert_select 'p', text: 'Two thirds content'
        end
        assert_select "div.#{@brand}-grid-column-one-third" do
          assert_select 'p', text: 'One third content'
        end
      end
    end

    test 'should raise an error if total width exceeds 100%' do
      error = assert_raises(ArgumentError) do
        ds_grid do |grid|
          2.times do
            grid.add_column(:two_thirds) do
              content_tag(:p, 'Two thirds content')
            end
          end
        end
      end
      assert_equal 'Total grid width exceeds 100%', error.message
    end

    test 'should render nested grid' do
      @output_buffer = ds_grid do |row|
        row.add_column(:two_thirds) do
          content_tag(:p, 'Outer two thirds content') +
            ds_grid do |inner_row|
              inner_row.add_column(:two_thirds) do
                content_tag(:p, 'Inner two thirds content')
              end
            end
        end
      end

      assert_select "div.#{@brand}-grid-row" do
        assert_select "div.#{@brand}-grid-column-two-thirds" do
          assert_select 'p', text: 'Outer two thirds content'
          assert_select "div.#{@brand}-grid-row" do
            assert_select "div.#{@brand}-grid-column-two-thirds" do
              assert_select 'p', text: 'Inner two thirds content'
            end
          end
        end
      end
    end
  end
end
