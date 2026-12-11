# Lost and Found for CUHK Facilities

Course demonstration for CSCI 3100. Not an official CUHK service.

**Members:** To King To, Chor Ching Nam

**Topic:** Option B, lost and found. Each facility keeps its own items, claims, and staff.

**Stack:** Ruby 3.4.10, Rails 8.1, PostgreSQL, RSpec, Cucumber, SimpleCov. Passwords use `has_secure_password`.

## What it does

- Staff of a facility log a found item: description, picture, category, found place, and optional name and student ID. Storage place and the staff note stay on the staff page. The GPS belongs to the facility.
- The public page shows the description, picture, category, date, facility, found place, the facility GPS, and status. A name is shown as the first letter of each part. A student ID keeps the first two and last two characters. The picture alt text is the description, not the name or student ID.
- A logged-in user can search by keyword, facility, category, and status, then claim an available or claim-pending item. The claim stores their email, student ID, and evidence. Those stay off the public page and are visible only to staff of that facility.
- The first claim marks the item claim pending. A later claim leaves a notice for that facility's staff.
- Staff set the claim window. An item that has a name can end that window immediately. After the window, new claims are refused.
- Staff approve one claim. The other claims do not succeed. Staff can mark the item collected only after that approval. A collected item takes no further claims. Claim records stay in the database.
- Staff of another facility get a denial for the staff page and for collect or approve, including by direct URL.

## Demo accounts

Password for every account is `password`.

| Email | Role | Facility |
| --- | --- | --- |
| library.staff@demo.test | staff | UNIVERSITY LIBRARY (H3) |
| sports.staff@demo.test | staff | UNIVERSITY SPORTS CENTRE (H21) |
| student@demo.test | student | none |

Seeded items: a black wallet at the library (named) and a blue water bottle at the sports centre.

## Setup

PostgreSQL must be running and reachable at `127.0.0.1`. Override with `PGHOST`, `PGUSER`, and `PGPASSWORD`.

```sh
bundle install
bin/rails db:prepare
bin/rails server
```

Open http://127.0.0.1:3000

## Tests and coverage

```sh
bundle exec rspec
bundle exec cucumber
bundle exec ruby script/check_coverage.rb
```

Or `bin/ci`. SimpleCov merges both runs and requires 80% line coverage of application code. The HTML report is `coverage/index.html`.

GitHub Actions runs the same steps on each push (`.github/workflows/ci.yml`).

### One TDD pass

The claim window was specified first in `spec/models/claim_spec.rb`: a claim after `claim_window_ends_at` is refused, and only a named item can end the window at once. `Item#claimable?` and `Item#end_claim_window_now!` were written to satisfy that example. The same file then locked stored email and student ID, and a single successful claim.

## Deploy

Vercel runs the app as a container from `Dockerfile.vercel` (`vercel.json` selects that preset). The process listens on port 80. On boot it migrates and seeds. The site is not deployed from this workspace yet.

Create a Postgres database (Neon or Vercel Postgres) and set these environment variables on the Vercel project:

| Name | Value |
| --- | --- |
| `DATABASE_URL` | Postgres URL, including `sslmode=require` for Neon |
| `SECRET_KEY_BASE` | `bin/rails secret` |
| `APP_HOST` | Custom domain, if it is not `*.vercel.app` |

`RAILS_ENV` is already `production` in the image. Connect the GitHub repository in Vercel and deploy. Preview hostnames under `*.vercel.app` are allowed.

Uploaded pictures use the local disk. Vercel stops the container after it is idle, so those files disappear. The demo pictures are reattached by `db:seed` on the next boot.

Fly.io remains available through `fly.toml` and `Dockerfile` (port 3000, no automatic seed):

```sh
fly auth login
fly apps create csci3100-lost-found
fly postgres create
fly postgres attach <postgres-app>
fly secrets set SECRET_KEY_BASE=$(bin/rails secret)
fly deploy
fly ssh console -C "bin/rails db:seed"
```

Label stays on the page: course demonstration, not an official CUHK service.

## Known limits

- A further claim notifies staff on the Notices page, not by email.
- After collection, new claims are refused. Older claim rows remain so staff can still see them.
- Fake accounts and synthetic items only.
