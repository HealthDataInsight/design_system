module DesignSystem
  module Nhsuk
    # NHS responsive table: explicit ARIA roles, plus a per-cell column heading
    # that the NHS frontend shows when the table stacks on small screens.
    class TableComponent < DesignSystem::Generic::TableComponent
      CELL_ROLES = { 'col' => 'columnheader', 'row' => 'rowheader' }.freeze

      def table_options
        { class: "#{brand}-table-responsive", role: 'table' }
      end

      def caption_classes
        "#{brand}-table__caption"
      end

      def html_cell_options(cell, **extra)
        super(cell, **extra, role: CELL_ROLES.fetch(extra[:scope], 'cell'))
      end

      def body_cell_content(cell, index)
        heading = content_tag(:span, table.columns[index][:content],
                              class: "#{brand}-table-responsive__heading", aria: { hidden: true })
        safe_join([heading, cell_content(cell)], ' ')
      end
    end
  end
end
