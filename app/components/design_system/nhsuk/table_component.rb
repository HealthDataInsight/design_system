module DesignSystem
  module Nhsuk
    # Responsive table: each body cell repeats its column heading for small screens.
    class TableComponent < DesignSystem::Generic::TableComponent
      def table_options
        { class: "#{brand}-table-responsive", role: 'table' }
      end

      def caption_classes
        "#{brand}-table__caption"
      end

      def column_header_options(column)
        super.merge(role: 'columnheader')
      end

      def body_cell_options(cell, index)
        super.merge(role: index.zero? ? 'rowheader' : 'cell')
      end

      def responsive_heading(index)
        content_tag(:span, table.columns[index][:content],
                    class: "#{brand}-table-responsive__heading", aria: { hidden: true })
      end
    end
  end
end
