# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What is Rectify

Rectify is a Ruby gem (v1.1.0) that provides lightweight patterns for building maintainable Rails apps: Form Objects, Commands, Presenters, and Query Objects. It's built on Virtus (attribute definitions/coercion) and Wisper (pub/sub for Commands). Requires Ruby >= 3.0, Rails >= 7.2.2.

## Commands

```bash
# Install dependencies
bundle install

# Run all specs
bundle exec rspec

# Run a single spec file
bundle exec rspec spec/lib/rectify/form_spec.rb

# Run a specific example by line number
bundle exec rspec spec/lib/rectify/form_spec.rb:42

# Lint
bundle exec rubocop

# Lint with auto-fix
bundle exec rubocop -A

# Database management (for test SQLite DB used by query specs)
rake db:migrate
rake db:schema
rake generate:migration[migration_name]
```

Note: `bundle exec rspec` automatically runs `rake db:migrate` before specs (called in spec_helper.rb).

## Architecture

All gem code lives in `lib/rectify/`. The four core components:

- **Form** (`form.rb`) — Virtus-based form objects with ActiveModel validations, replacing Strong Parameters. Supports population from params, models, and JSON. Nested form validation and deep context passing via `#with_context`.
- **Command** (`command.rb`) — Wisper-based service objects. `.call` instantiates and invokes `#call`, broadcasting events (`:ok`, `:invalid`, etc.) handled via `on(:event)` blocks in controllers.
- **Presenter** (`presenter.rb`) — Virtus-based view models with access to view helpers via `#attach_controller`. Used with `Rectify::ControllerHelpers#present`.
- **Query** (`query.rb`) — Wraps `ActiveRecord::Relation` or raw SQL results. Supports composition via `|` (set union/merge). `NullQuery` serves as identity element.

Supporting modules:
- `ControllerHelpers` (`controller_helpers.rb`) — provides `present`, `presenter`, and `expose` methods for controllers
- `SqlQuery` (`sql_query.rb`) — mixin for raw SQL query objects (define `model`, `sql`, `params` methods)
- `BuildFormFromModel` / `FormAttribute` / `FormatAttributesHash` — internal form-building machinery
- `RSpec helpers` (`rspec/`) — `stub_query`, `stub_command`, `DatabaseReporter`

## Test Setup

- Specs are in `spec/lib/rectify/`, fixtures in `spec/fixtures/`
- Uses SQLite (`spec/db/development.sqlite3`), configured in `spec/config/database.yml`
- Each test runs in a transaction that rolls back (see `spec_helper.rb`)
- Version is in `lib/rectify/version.rb`

## Style

- RuboCop with rubocop-performance, rubocop-rspec, rubocop-rake
- 2-space indentation, no class documentation required (`Style/Documentation: false`)
- Hash rocket syntax (`:key => value`) is used throughout the codebase, not symbol shorthand

## Releases

Releases are published as git tags on GitHub (https://github.com/Mechetel/rectify/tags), not via a separate CHANGELOG or gem push workflow tracked in this repo.

To cut a release:

1. Bump `VERSION` in `lib/rectify/version.rb` (SemVer: patch for fixes, minor for backward-compatible features, major for breaking changes).
2. Run `bundle install` so `Gemfile.lock` picks up the new local gem version.
3. Commit the version bump.
4. Tag the commit `vX.Y.Z` (matches the existing tag history, e.g. `v2.0.0`, `v2.1.0`).
5. Push both the commit and the tag: `git push` and `git push origin vX.Y.Z`.
