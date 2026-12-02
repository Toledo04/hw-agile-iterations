# CHIP 10.5: ActionMap (Team 20)

[![All Specs](https://github.com/cs169/fa26-team-20-chip-10.5/actions/workflows/specs.yml/badge.svg)](https://github.com/cs169/fa26-team-20-chip-10.5/actions/workflows/specs.yml)

ActionMap lets users learn about their representatives, find political events in their area, and share news items. Our team built the congress.gov bills feature: search bills by congress and bill type, save a bill with its summary, link bills to their sponsoring representatives, and see how the House voted.

## Basic Info

- **Team:** 20
- **Deployed app:** https://actionmap-team20.onrender.com
- **Repo:** https://github.com/cs169/fa26-team-20-chip-10.5
- **Team members:** Hyoungmin Choi, Jesus Toledo, Erica Nassar

## Running the App Locally

1. Install Ruby (version in `.ruby-version`, currently 3.3.13) and Node.js 22.
2. Get `config/master.key` from a teammate privately. It decrypts the congress.gov API key and the GitHub/Google OAuth credentials. Never commit it.
3. Install dependencies, set up the database, and start the app:

```sh
bundle install
npm install
bin/rails db:setup
bin/dev
```

4. Open http://localhost:3000.

## Running the Tests

```sh
bundle exec rspec                # unit and controller specs
bundle exec cucumber             # user-facing scenarios
bundle exec cucumber -p a11y     # accessibility scenarios (axe)
bundle exec rubocop              # Ruby style
bundle exec haml-lint            # view style
bin/coverage-report              # summarize the merged coverage report
```

All three test runs add to the same coverage report (settings in `.simplecov`). Open `coverage/index.html` to see it line by line. External APIs (congress.gov, Geocodio) are stubbed in tests, so they run without network access.

On GitHub, the **All Specs** workflow runs on every pull request, posts a coverage summary, and uploads the full HTML report as the `coverage` artifact. Merging to `main` deploys to Render automatically.
