# Lost and Found for CUHK Facilities

Course demonstration for CSCI 3100. Not an official CUHK service.

**Members:** To King To, Chor Ching Nam

**Topic:** Option B, lost and found. Each facility keeps its own items, claims, and staff.

**Repository:** https://github.com/left0807/csci3100-proj-lost-n-found

**Deployed site:** https://csci3100-proj-lost-n-found-ruddy.vercel.app/

**Video:** [2–3 minute demonstration](https://mycuhk-my.sharepoint.com/personal/1155236419_link_cuhk_edu_hk/_layouts/15/stream.aspx?id=%2Fpersonal%2F1155236419%5Flink%5Fcuhk%5Fedu%5Fhk%2FDocuments%2F2026%2D12%2D11%2021%2D04%2D33%2Emov&nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&ga=1&referrer=StreamWebApp%2EWeb&referrerScenario=AddressBarCopied%2Eview%2E0845441d%2D3b29%2D4b11%2D8d20%2D36db39ea78db)

**Stack:** Ruby 3.4.10, Bundler 4.0.21, Rails 8.1.4, PostgreSQL 16, RSpec, Cucumber, SimpleCov. Passwords use `has_secure_password`.

## What it does

- Staff of a facility log a found item: description, picture, category, found place, and optional name and 10-digit CUHK student ID. Storage place and the staff note stay on the staff page. The GPS belongs to the facility.
- The public page shows the description, picture, category, date, facility, found place, the facility GPS, and status. A name is shown as the first letter of each part. A student ID keeps the first two and last two characters. The picture alt text is the description, not the name or student ID.
- Anyone can search the public listing by keyword, facility, category, and status. The campus map sits at the top of that list and shows facilities with outstanding found items. Choosing a stamp filters the list to that facility.
- Users sign up with a CUHK email (`@link.cuhk.edu.hk` or `@cuhk.edu.hk`) and simulated verification code, choosing either the student role or staff for one or more facilities.
- A logged-in user can claim an available or claim-pending item. The claim stores their email, 10-digit integer student ID, and evidence. Those stay off the public page and are visible only to staff of that facility.
- Every claim marks the item claim pending and leaves a notice for that facility's staff. Approving a claim leaves a notice asking that student to collect the item.
- Staff set the claim window. An item that has a name can end that window immediately. After the window, new claims are refused.
- Staff approve one claim. The other claims do not succeed. Staff can mark the item collected only after that approval. A collected item takes no further claims. Claim records stay in the database.
- Staff of another facility get a denial for the staff page and for collect or approve, including by direct URL.

## Demo accounts

Password for every account is `password`.

| Email | Role | Facility |
| --- | --- | --- |
| library.staff@cuhk.edu.hk | staff | UNIVERSITY LIBRARY (H3) |
| sports.staff@cuhk.edu.hk | staff | UNIVERSITY SPORTS CENTRE (H21) |
| campus.staff@cuhk.edu.hk | staff | every facility in the campus directory |
| student@cuhk.edu.hk | student | none |

Library staff and sports staff cannot open each other's staff records. The campus account is a separate demo login that covers every facility.

Seeded items include a named black wallet at the library and a blue tumbler at the sports centre, plus other found items at facilities across the campus. Names, student IDs, and notes in the demo are synthetic.

## Setup

PostgreSQL must be running and reachable at `127.0.0.1`. Override with `PGHOST`, `PGUSER`, and `PGPASSWORD`.

```sh
bundle install
bin/rails db:prepare
bin/rails db:seed
bin/rails server
```

`db:prepare` creates the database and loads the schema. `db:seed` loads the campus directory, the demo accounts, and the found items. Open http://127.0.0.1:3000

## Tests and coverage

```sh
bin/rails db:test:prepare
bundle exec rspec
bundle exec cucumber
bundle exec ruby script/check_coverage.rb
```

Or `bin/rails db:test:prepare && bin/ci`.

- **Suite:** 44 RSpec unit/request examples and 4 Cucumber acceptance scenarios (42 steps).
- **Coverage:** **95.68% line coverage** (288 / 301 lines).
- **Method:** SimpleCov (`"rails"` profile in `spec/start_coverage.rb`) merges the RSpec and Cucumber runs via `script/check_coverage.rb`, excluding unused `/jobs/`, `/channels/`, and `/mailers/`, and enforces a minimum of 80% line coverage. The HTML report is written to `coverage/index.html`.

GitHub Actions runs those same steps on every push and pull request. The run for `1bd2ec7` is [CI](https://github.com/left0807/csci3100-proj-lost-n-found/actions/runs/48786045442).

### One TDD pass

The claim window was specified first in `spec/models/claim_spec.rb`: a claim after `claim_window_ends_at` is refused, and only a named item can end the window at once. `Item#claimable?` and `Item#end_claim_window_now!` were written to satisfy that example. The same file then locked stored email and student ID, and a single successful claim. Cucumber covers the same three stories: log a found item, submit a claim, and review and collect, plus a cross-facility denial.

## Deploy

The graded deployment is https://csci3100-proj-lost-n-found-ruddy.vercel.app/

Vercel runs the app as a container from `Dockerfile.vercel`. The process listens on port 80. On boot it migrates and seeds. The page footer labels the site as a CSCI 3100 course demonstration and not an official CUHK service.

Uploaded pictures in production are stored in PostgreSQL (`active_storage_files`) so they persist across container restarts.

## Reused material

- The Rails application started from the Rails 8 generator.
- The campus directory is the CUHK Campus Development Office building list, stored in the seed data.
- Building coordinates come from OpenStreetMap footprints.
- The map uses Leaflet 1.9.4 and OpenStreetMap tiles.
- Seed photographs are CC0 or public domain, except these Wikimedia Commons CC BY-SA files: Folding umbrella 01 (Kritzolina, 4.0), Earbuds (88133) (DiwangPingkian, 3.0), Newone Grand spiral notebook A7 (Newone, 4.0), TWSBI Eco fountain pen (August Geyler, 4.0), Car Keys (Mpelletier1, 3.0), HP Mouse M-U0031-O-1680 (Raimond Spekking, 4.0), and Kingston DataTraveler G4 (Dmitry Makeev, 4.0).

## AI assistance

Cursor was used to draft and revise application code, tests, seeds, and this README. The group checked the behaviour against the course brief and the test suite.

## Known limits

- Notices stay on the Notices page. Nothing is sent by email.
- After collection, new claims are refused. Older claim rows remain so staff can still see them.
- Fake accounts and synthetic items only.
