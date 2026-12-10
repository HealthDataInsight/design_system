require_relative 'frontend_helpers'

# NHS specifics for the make_nhsuk task (see FrontendHelpers).
module NhsukHelpers
  extend FrontendHelpers

  EXAMPLE_VERSION = '9.3.0'.freeze
  SCSS_DIRS = %w[components core].freeze
  SCSS_ROOT_FILES = %w[index.scss nhsuk.scss].freeze
  JS_FILES = %w[nhsuk.js nhsuk-frontend.min.js nhsuk-frontend.min.js.map].freeze
end

desc 'Update the NHSUK frontend to a specific version'
task :make_nhsuk, [:version] do |_t, args|
  NhsukHelpers.make(args[:version], 'nhsuk')
end
