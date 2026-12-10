# Summary list component tests shared by every brand. Including classes set @brand in setup.
module SharedSummaryListTests
  extend ActiveSupport::Concern

  included do
    test 'renders multiple value in a summary list' do
      @output_buffer = ds_summary_list do |list|
        list.add_row(key: 'X') do |row|
          row.add_value('Y')
          row.add_value('Z')
        end
      end

      assert_select("dt.#{@brand}-summary-list__key", text: 'X')
      assert_select("dd.#{@brand}-summary-list__value p", text: 'Y')
      assert_select("dd.#{@brand}-summary-list__value p", text: 'Z')
    end

    test 'renders a summary list with an action and hidden text' do
      @output_buffer = ds_summary_list do |list|
        list.add_row(key: 'Actions') do |row|
          row.add_action('Edit', { path: '/edit', hidden_text: 'this record' })
        end
      end

      visually_hidden = @brand == 'nhsuk' ? 'nhsuk-u-visually-hidden' : 'govuk-visually-hidden'
      assert_select("dd.#{@brand}-summary-list__actions") do
        assert_select("a.#{@brand}-link[href='/edit']") do
          assert_select("span.#{visually_hidden}", text: 'this record')
        end
      end
    end

    test 'renders multiple actions in a summary list' do
      @output_buffer = ds_summary_list do |list|
        list.add_row(key: 'Actions') do |row|
          row.add_value('Item')
          row.add_action('Edit', { path: '/edit' })
          row.add_action('Delete', { path: '/delete' })
        end
      end

      assert_select("dd.#{@brand}-summary-list__actions")
      assert_select("ul.#{@brand}-summary-list__actions-list")
      assert_select("li.#{@brand}-summary-list__actions-list-item a[href='/edit']", text: 'Edit')
      assert_select("li.#{@brand}-summary-list__actions-list-item a[href='/delete']", text: 'Delete')
    end

    test 'renders an action with custom html options' do
      @output_buffer = ds_summary_list do |list|
        list.add_row(key: 'Definition') do |row|
          row.add_action('View definition', path: '#definition', hidden_text: 'of the cohort',
                                            target: 'data-cohort')
        end
      end

      assert_select("dd.#{@brand}-summary-list__actions a.#{@brand}-link[target='data-cohort']",
                    text: /View definition/)
    end

    test 'renders without actions' do
      @output_buffer = ds_summary_list do |list|
        list.add_row('Age', 30)
      end

      assert_select("div.#{@brand}-summary-list__row.#{@brand}-summary-list__row--no-actions") do
        assert_select("dt.#{@brand}-summary-list__key", text: 'Age')
        assert_select("dd.#{@brand}-summary-list__value", text: '30')
        assert_select("dd.#{@brand}-summary-list__actions", text: '', count: 0)
      end
    end

    test 'renders an empty value cell when values are nil' do
      @output_buffer = ds_summary_list do |list|
        list.add_row(key: 'Age') do |row|
          row.add_action('View', { path: '/view' })
        end
      end

      assert_select("div.#{@brand}-summary-list__row") do
        assert_select("dt.#{@brand}-summary-list__key", text: 'Age')
        assert_select("dd.#{@brand}-summary-list__value", text: '')
        assert_select("dd.#{@brand}-summary-list__actions a[href='/view']", text: 'View')
      end
    end
  end
end
