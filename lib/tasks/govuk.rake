require_relative 'frontend_helpers'

# GOV.UK specifics for the make_govuk task (see FrontendHelpers).
module GovukHelpers
  extend FrontendHelpers

  EXAMPLE_VERSION = '5.9.0'.freeze
  SCSS_DIRS = %w[components core helpers objects overrides settings tools utilities vendor].freeze
  SCSS_ROOT_FILES = %w[_base.scss all.scss index.scss].freeze
  JS_FILES = %w[govuk-frontend.min.js govuk-frontend.min.js.map].freeze

  def self.remove_source_maps(version, brand)
    Dir.glob("#{FrontendHelpers::STYLESHEET_PATH}/#{versioned_dir(version, brand)}/**/**/*.scss").each do |file|
      content = File.read(file)
      content.gsub!(%r{/\*# sourceMappingURL=.*\.scss\.map \*/\n?}, '')
      content = "#{content.rstrip}\n"
      File.write(file, content)
    end
  end
end

desc 'Update the GOVUK frontend to a specific version'
task :make_govuk, [:version] do |_t, args|
  GovukHelpers.make(args[:version], 'govuk')
end
