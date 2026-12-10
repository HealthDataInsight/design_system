# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed

- Moved the `alert_and_notice` partial from `app/views/layouts/` to `app/views/shared/`; apps that override it must move their copy to match.
- `ds_pagination` now HTML-escapes `previous_label`/`next_label` unless they are `html_safe`.
- `ds_render_template` now raises `ArgumentError` for an unregistered brand or a layout other than `application`,
  `full_page` or `left_panel`.
- `ds_start_button` now adds caller-supplied classes to its own, and ignores caller `href` and `role` overrides.

### Fixed

- The generic pagination renderer now derives its arrow icon classes from the brand, not from NHS.UK.
- GOV.UK and NHS layout scripts now carry the CSP nonce, so they run under a nonce-based `script-src`.
- `DesignSystem::Branded` methods are no longer routable as controller actions.

### Security

- `make_govuk` and `make_nhsuk` now anchor version validation to the whole string (`\A...\z`) and call
  `npm install` without a shell, so a multi-line version argument can no longer run extra shell commands.

## [0.17.0] - 2026-11-04

### Changed

- Updated `ds_summary_card` to allow a card's title heading level to be specified via constructor options.

### Fixed

- The generic pagination renderer now derives its arrow icon classes from the brand, not from NHS.UK.
- Fixed the GOVUK `PaginationRenderer` rendering the gap between page numbers as a bare `span`, which is not a
  permitted child of the pagination list and displayed no visible ellipsis. It now renders the GOV.UK ellipses list
  item.
- Fixed an issue with the GOVUK `PaginationRenderer` that resulted in ARIA attributes being emitted as a stringified
  Ruby hash in the generated HTML.

## [0.16.0] - 2026-10-01

### Added

- Added `ds_root_path`, an overridable helper method controlling where the brand header logo links (defaults to the consuming application's `root_path`), so apps whose home page isn't named `:root` can point it elsewhere.

### Fixed

- The generic pagination renderer now derives its arrow icon classes from the brand, not from NHS.UK.
- Fixed an issue with the HTML generated from the GOVUK `PaginationRenderer` where `li` elements had no valid
  parent element (`ul`, `ol`, `menu`).

## [0.15.2] - 2026-09-30

### Changed

- Migrated `ds_code` and `ds_fixed_elements` (backlink, breadcrumbs, main heading, lead paragraph and form) from PORO builders to ViewComponents (no API change).
- Raised the minimum supported Rails to 7.2 (dropped Rails < 7.2, which is end-of-life).
- Test suite now runs in CI against Rails 7.2, 8.0 and 8.1, confirming support across those versions.

### Fixed

- The generic pagination renderer now derives its arrow icon classes from the brand, not from NHS.UK.
- Fixed `ds_form_with` raising `ArgumentError: Passed nil to the :model argument` on Rails 8.0 when called without a model (e.g. with only a `url:`).
- Fixed `ds_check_box` rendering a mangled label (e.g. `Role/made up...`) on Rails 7.2+ for values containing or ending with a dot and having no custom translation; the literal value is now shown.

## [0.15.1] - 2026-09-09

### Changed

- Fixed NHS `ds_button` reversed style

## [0.15.0] - 2026-08-11

### Added

- Added `ds_summary_card` to group a titled summary list (or any content) with optional actions, rendered brand-agnostically as an NHS UK card or a GOV.UK summary card
- Refurbished the preview pages in the dummy app
- Reworked the dummy app home page into a "Get started" guide that orients developers around the site's Styles, Components and Utilities sections, shows the bundled GOV.UK and NHS UK Frontend versions, and links to the gem, repository and changelog
- Added a Utilities section to the dummy app for JavaScript behaviours (Stimulus controllers and time ago)
- Added `ds_code` to render a block of code

### Changed

- Migrated `ds_panel`, `ds_callout`, `ds_details`, `ds_heading`, `ds_action_link`, `ds_start_button`, and `ds_list` from PORO builders to ViewComponents (no API change).
- Migrated `ds_button_tag`, `ds_inset_text`, `ds_grid`, `ds_link_to`, `ds_notice`, `ds_alert`, breadcrumbs (via fixed-elements), `ds_paragraph`, `ds_summary_list`, `ds_tab`, and `ds_table` from PORO builders to ViewComponents (no API change).
- Updated component tests to better mirror the NHS/GOVUK guidelines.

### Fixed

- The generic pagination renderer now derives its arrow icon classes from the brand, not from NHS.UK.
- Fixed radio fieldset preview components to correctly display multiple options.
- Fixed GOV.UK `ds_summary_list` to render a single value inline instead of wrapping it in a `govuk-body` paragraph, matching the GOV.UK summary list markup (multi-value rows still use paragraphs).

## [0.14.0] - 2026-05-01

### Fixed

- The generic pagination renderer now derives its arrow icon classes from the brand, not from NHS.UK.
- Fixed notification banner content heading

## [0.13.2] - 2026-03-17

### Fixed

- The generic pagination renderer now derives its arrow icon classes from the brand, not from NHS.UK.
- Moved grid_test from lib folder to test folder

## [0.13.1] - 2026-03-13

## Fixed
- Bumped JS version

## [0.13.0] - 2026-03-11

### Added

- Added `ds_list` for plain lists, bullet lists, and numberedlists
- Added `ds_paragraph` for creating a normal `<p>` body paragraph, and `lead_paragraph` to `fixed_elements` for creating a page-top introductory paragraph
- Added `ds_inset_text` for differentiating a block of text (e.g. quotes) from the surrounding content
- Added `ds_grid` for building grid layout

### Fixed

- The generic pagination renderer now derives its arrow icon classes from the brand, not from NHS.UK.
- Fixed issue in `ds_summary_list` where additional HTML options (such as `target`) were not supported, and resolved formatting problems when a row contained no values
- Fixed the broken cypress test for the footer

### Changed

- `ds_summary_list` for NHSUK now supports mixed rows with and without actions
- `ds_notice` now works with success banner and custom banner text

## [0.12.0] - 2026-02-02

### Changed

- Updated NHSUK to 10.3.1

### Added

- Added action link
- Added `back_link` to fixed elements

### Fixed

- The generic pagination renderer now derives its arrow icon classes from the brand, not from NHS.UK.
- Fixed `ds_check_box` label issue when value ends with dot

## [0.11.0] - 2026-01-16

### Changed

- `ds_alert` and `ds_notice` now accept block content for complex HTML, in addition to plain text strings
- String parameters to `ds_alert` and `ds_notice` are now treated as plain text (no HTML processing)

## [0.10.0] - 2026-01-07

### Added

- Added details component.

## [0.9.5] - 2025-12-15

## Fixed

- Check that the consuming app is using importmap before configuring it

## [0.9.4] - 2025-12-09

## Fixed

- Load the Branded concern before each request (in development)

## [0.9.3] - 2025-10-13

## Fixed

- Reverting the ignoring of all.rb autoloading via Zeitwerk.

## [0.9.2] - 2025-10-08

## Fixed

- Adding a stub class for all.rb to make zeitwerk happy

## [0.9.1] - 2025-10-08

### Fixed

- The generic pagination renderer now derives its arrow icon classes from the brand, not from NHS.UK.
- Fixed Zeitwerk on_file_autoloaded issue for all.rb (by adding it to ignore list)

## [0.9.0] - 2025-10-06

### Changed

- Updated the inclusive language workflow, rubocop fixes and YAML linting
- Changed NHSUK search bar visibility depending on setting of @searchbar_url

### Added

- Added rake task to deploy_to_rubygems
- Added searchbar to govuk header , adapting logic from nhsuk search bar

## [0.8.1] - 2025-09-04

### Fixed

- The generic pagination renderer now derives its arrow icon classes from the brand, not from NHS.UK.
- Built the missing static JavaScript asset
- Made the build (rake) task less brittle

## [0.8.0] - 2025-09-04

### Added

- Added the ability to manage footer links and copyright notice

### Fixed

- The generic pagination renderer now derives its arrow icon classes from the brand, not from NHS.UK.
- Cleaned up require calls with Zeitwerk
- DRYed up use of the CssHelper and moved it under the DesignSystem namespace
- Moved GOVUK test helpers under the DesignSystem namespace for reuse in plugins

## [0.7.0] - 2025-08-22

### Added

- Added a registry for specific design system (known as brand) adapters
- Builders for buttons, breadcrumbs, callouts, headings, links, pagination, etc
- Components for summary lists, tabs and tables
- Added Cypress for end-to-end testing
- Added FormBuilders to with Rails signatures (where possible)
- Supports multiple layouts

[unreleased]: https://github.com/HealthDataInsight/design_system/compare/v0.17.0...HEAD
[0.17.0]: https://github.com/HealthDataInsight/design_system/compare/v0.16.0...v0.17.0
[0.16.0]: https://github.com/HealthDataInsight/design_system/compare/v0.15.2...v0.16.0
[0.15.2]: https://github.com/HealthDataInsight/design_system/compare/v0.15.1...v0.15.2
[0.15.1]: https://github.com/HealthDataInsight/design_system/compare/v0.15.0...v0.15.1
[0.15.0]: https://github.com/HealthDataInsight/design_system/compare/v0.14.0...v0.15.0
[0.14.0]: https://github.com/HealthDataInsight/design_system/compare/v0.13.2...v0.14.0
[0.13.2]: https://github.com/HealthDataInsight/design_system/compare/v0.13.1...v0.13.2
[0.13.1]: https://github.com/HealthDataInsight/design_system/compare/v0.13.0...v0.13.1
[0.13.0]: https://github.com/HealthDataInsight/design_system/compare/v0.12.0...v0.13.0
[0.12.0]: https://github.com/HealthDataInsight/design_system/compare/v0.11.0...v0.12.0
[0.11.0]: https://github.com/HealthDataInsight/design_system/compare/v0.10.0...v0.11.0
[0.10.0]: https://github.com/HealthDataInsight/design_system/compare/v0.9.5...v0.10.0
[0.9.5]: https://github.com/HealthDataInsight/design_system/compare/v0.9.4...v0.9.5
[0.9.4]: https://github.com/HealthDataInsight/design_system/compare/v0.9.3...v0.9.4
[0.9.3]: https://github.com/HealthDataInsight/design_system/compare/v0.9.2...v0.9.3
[0.9.2]: https://github.com/HealthDataInsight/design_system/compare/v0.9.1...v0.9.2
[0.9.1]: https://github.com/HealthDataInsight/design_system/compare/v0.9.0...v0.9.1
[0.9.0]: https://github.com/HealthDataInsight/design_system/compare/v0.8.1...v0.9.0
[0.8.1]: https://github.com/HealthDataInsight/design_system/compare/v0.8.0...v0.8.1
[0.8.0]: https://github.com/HealthDataInsight/design_system/compare/v0.7.0...v0.8.0
[0.7.0]: https://github.com/HealthDataInsight/design_system/releases/tag/v0.7.0
