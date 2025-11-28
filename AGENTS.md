# Repository Guidelines

## Project Structure & Module Organization
- Rails 8.1 app targeting Ruby 3.3.10 (`.ruby-version`). Core MVC lives in `app/` (`controllers`, `models`, `views`, `services`, Stimulus controllers in `app/javascript/controllers`). Styling is Tailwind-first in `app/assets/stylesheets` with builds in `app/assets/builds`.
- Tests use Minitest under `test/` (`models`, `controllers`, `integration`, `system` for Capybara/Selenium). Fixtures sit in `test/fixtures`.
- SQLite databases are stored under `storage/` (`config/database.yml`), alongside Active Storage artifacts. Specs/notes are in `claudedocs/` and `docs/`.

## Build, Test, and Development Commands
- `bin/setup` to install gems, set up DB, and bootstrap; add `--skip-server` to avoid auto-start.
- `bin/dev` runs the app (port 6000 per `Procfile.dev`) plus Solid Queue worker; use this for local development.
- `bin/rails test` (all unit/integration), `bin/rails test:system` for browser/system specs, or `bin/rails test test/models/foo_test.rb:12` for a single line.
- Quality and security: `bin/rubocop`, `bin/brakeman`, `bin/bundler-audit`, `bin/importmap audit`. `bin/ci` runs the full suite before merging.

## Coding Style & Naming Conventions
- RuboCop Rails Omakase governs Ruby style (2-space indent, snake_case methods, CamelCase classes/modules). Keep controllers skinny; favor service objects in `app/services`.
- Stimulus controllers named `*_controller.js` with action/data attributes in views; avoid inline JavaScript in ERB.
- Prefer Tailwind utilities over custom CSS; extract reusable UI into partials. Maintain existing visual direction—avoid redesigns unless requested.

## Testing Guidelines
- Add `*_test.rb` alongside new code; mirror folder structure. Use fixtures or factories consistently within `test/fixtures`.
- Cover model validations/callbacks, controller behaviors, and user-facing flows with system tests. For regressions, pin a minimal repro in `test/system`.
- Run `bin/rails test` (or narrower scope) before pushing; include `bin/rubocop`/security scans when touching backend logic.

## Commit & Pull Request Guidelines
- Use concise, imperative commit subjects (e.g., `Add Stimulus controller for uploads`) and reference tickets/issues where relevant.
- PRs should include a short summary, testing notes (`bin/ci` output or commands run), migration/seed impacts, and screenshots or recordings for UI changes. Note any feature flags or ENV keys touched.

## Security & Configuration Tips
- Secrets/credentials belong in environment variables (`.env` locally). Rotate any exposed keys and avoid adding new secrets to git.
- Database lives in `storage/`; ensure `rails db:prepare` runs before tests. Background jobs rely on Solid Queue (started by `bin/dev` or `bin/rails solid_queue:start` when needed).
