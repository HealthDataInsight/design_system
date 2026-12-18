require 'test_helper'
require 'json'
require 'yaml'

# Guards the WCAG CI workflows: tools come from lockfiles / pinned versions and
# the dummy server must be ready (or the step fail) before pa11y runs.
class AccessibilityWorkflowsTest < ActiveSupport::TestCase
  ROOT = File.expand_path('..', __dir__)

  %w[wcag2aa wcag2aaa].each do |name|
    workflow = YAML.safe_load_file(File.join(ROOT, ".github/workflows/#{name}.yml"))
    job = workflow['jobs']['test_accessibility']
    runs = job['steps'].filter_map { |step| step['run'] }

    test "#{name} does not use a floating Node version" do
      refute(job['steps'].any? { |step| step.dig('with', 'node-version') == 'latest' })
      assert(job['steps'].any? { |step| step['uses']&.start_with?('jdx/mise-action') })
    end

    test "#{name} only runs pa11y-ci from the lockfile" do
      assert(runs.any? { |run| run.include?('npm ci') })
      npx_lines = runs.flat_map(&:lines).grep(/\bnpx\b/)
      assert_not_empty npx_lines
      npx_lines.each { |line| assert_includes line, 'npx --no-install' }
    end

    test "#{name} waits for the server instead of sleeping" do
      start = runs.find { |run| run.include?('bin/dev') }
      assert_no_match(/\bsleep\b/, start)
      assert_match(/curl .*--fail/m, start)
      assert_match(/\|\| \{ cat .*; exit 1; \}/, start)
      assert(runs.any? { |run| run.include?('dartsass:build') })
      assert job['timeout-minutes']
    end
  end

  test 'pa11y-ci is pinned to an exact version in the root lockfile' do
    version = JSON.parse(File.read(File.join(ROOT, 'package.json')))['devDependencies']['pa11y-ci']
    assert_match(/\A\d+\.\d+\.\d+\z/, version)
    lock = JSON.parse(File.read(File.join(ROOT, 'package-lock.json')))
    assert_equal version, lock['packages']['node_modules/pa11y-ci']['version']
    assert lock['packages']['node_modules/pa11y-ci']['integrity']
  end

  test 'Node is pinned in .mise.toml' do
    assert_match(/^node = "\d+"$/, File.read(File.join(ROOT, '.mise.toml')))
  end
end
