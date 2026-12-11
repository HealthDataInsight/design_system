module DesignSystem
  # Mixin that derives the design-system brand name from the including class's
  # second-level namespace (e.g. `DesignSystem::Govuk::PanelComponent` → `'govuk'`).
  # Available on both the class and its instances, so a subclass in another
  # brand's namespace (e.g. `Nhsuk::FormBuilder < Govuk::FormBuilder`) reports
  # its own brand.
  module BrandDerivable
    extend ActiveSupport::Concern

    class_methods do
      def brand
        name.split('::')[1].underscore
      end
    end

    delegate :brand, to: :class
  end
end
