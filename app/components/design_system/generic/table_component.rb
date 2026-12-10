module DesignSystem
  module Generic
    # Table rendered by ds_table. Wraps a caption, header row and body rows
    # built via the Table data object. Brands customise the shared template by
    # overriding the table/caption/cell helpers below.
    class TableComponent < DesignSystem::BaseComponent
      def initialize(table:, **options)
        super()
        @table = table
        @options = options
      end

      attr_reader :table, :options

      def table_options
        { class: "#{brand}-table" }
      end

      def caption_classes
        "#{brand}-table__caption #{brand}-table__caption--m"
      end

      # Content of a tbody cell; brands may decorate it.
      def body_cell_content(cell, _index)
        cell_content(cell)
      end

      def cell_content(cell)
        if cell[:content].is_a?(Numeric)
          cell[:content].to_s
        elsif cell[:content].is_a?(Proc)
          capture(&cell[:content])
        else
          cell[:content]
        end
      end

      def cell_numeric?(cell)
        cell[:options][:type] == 'numeric'
      end

      def html_cell_options(cell, **extra)
        cell[:options].except(:type).merge(extra)
      end

      def header_classes(cell)
        classes = "#{brand}-table__header"
        classes += " #{brand}-table__header--numeric" if cell_numeric?(cell)
        classes
      end

      def data_cell_classes(cell)
        classes = "#{brand}-table__cell"
        classes += " #{brand}-table__cell--numeric" if cell_numeric?(cell)
        classes
      end
    end
  end
end
