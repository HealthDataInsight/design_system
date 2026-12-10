if ENV['COVERAGE']
  require 'simplecov'
  SimpleCov.start 'rails'
  puts 'Required SimpleCov'
end

# Configure Rails Environment
ENV['RAILS_ENV'] = 'test'

require_relative '../test/dummy/config/environment'
ActiveRecord::Migrator.migrations_paths = [File.expand_path('../test/dummy/db/migrate', __dir__)]
require 'rails/test_help'
require 'mocha/minitest'

builds_dir = File.expand_path('dummy/app/assets/builds', __dir__)
expected_builds = %w[application.css govuk.css nhsuk.css]
unless expected_builds.all? { |f| File.exist?(File.join(builds_dir, f)) }
  silence_warnings { Rails.application.load_tasks }
  Rake::Task['dartsass:build'].invoke
end

# Load fixtures from the engine
if ActiveSupport::TestCase.respond_to?(:fixture_paths=)
  ActiveSupport::TestCase.fixture_paths = [File.expand_path('fixtures', __dir__)]
  ActionDispatch::IntegrationTest.fixture_paths = ActiveSupport::TestCase.fixture_paths
  ActiveSupport::TestCase.file_fixture_path = "#{File.expand_path('fixtures', __dir__)}/files"
  ActiveSupport::TestCase.fixtures :all
end

# Shared test modules and helpers
Dir[File.expand_path('support/**/*.rb', __dir__)].each { |f| require f }
