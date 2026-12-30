# Architecture

This document describes how Kestrel is organized and why. It is the reference for every phase in the roadmap.

## Goals

- Answer one question with data: **what brings people who pay?** Keywords, rankings, campaigns and app performance in one place.
- Run on your own machine, with your own accounts. No server, no subscription.
- Support two business models from day one: **paid apps** and **free apps with ads and subscriptions**.
- Markets for the MVP: **Brazil (`br`) and United States (`us`)**.

## Non-goals (for now)

- A web version or a hosted service.
- Mobile apps.
- Paid data providers.

## Packages

Kestrel is a Dart monorepo using [pub workspaces](https://dart.dev/tools/pub/workspaces).

```
kestrel/
├── packages/
│   ├── kestrel_core/   Pure Dart. Data sources, metrics, storage, config.
│   └── kestrel_cli/    Command line interface. Depends on kestrel_core.
├── apps/
│   └── kestrel_app/    Flutter desktop app (macOS, Linux, Windows). Depends on kestrel_core.
├── docs/
└── assets/
```

**Rule:** all logic lives in `kestrel_core`. The CLI and the app are thin layers that call it. Anything the app can show, the CLI can produce, and the other way around.

### kestrel_core

```
lib/src/
├── config/         kestrel.yaml parsing and validation
├── credentials/    reading credentials from the local credentials file
├── storage/        SQLite database, migrations, repositories
├── auth/           JWT signing (ES256, RS256), service accounts, OAuth
├── sources/        one folder per external service (see Integrations)
├── currency/       ECB exchange rates and conversion
├── metrics/        formulas from docs/METRICS.md
├── performance/    performance syncs, the sync job, the performance report
├── campaigns/      campaign links, results and the campaign report
├── website/        the Search Console report and content opportunities
├── content/        content suggestions and Markdown drafts for review
├── automation/     the daily schedule, run status and logs
└── reports/        report models, plus HTML, CSV and JSON renderers
```

Each source exposes a small interface and hides the transport (public endpoint, official API, exported report file). That way a source that breaks can be fixed or replaced without touching metrics or reports.

### kestrel_cli

Commands map to jobs and reports in the core:

```
kestrel init                     create kestrel.yaml
kestrel keywords research <seed> expand and score keywords
kestrel keywords relevance ...   mark keywords core, related or irrelevant for an app
kestrel keywords track           record today's rankings for tracked keywords
kestrel keywords trends <k>      searches rising or falling, from Google Trends
kestrel keywords calibration     compare the popularity estimate with official numbers
kestrel metadata record <app>    record a title, subtitle or keywords change
kestrel metadata compare <n>     compare rankings before and after a change
kestrel sync                     pull performance data from every connected service
kestrel report <app>             performance for a period, from synced data
kestrel auth admob               sign in to AdMob in a browser
kestrel auth google-ads          sign in to Google Ads (Keyword Planner) in a browser
kestrel campaign link <app> <n>  generate and save tracked store links
kestrel campaign report <app>    page views, downloads and revenue per campaign
kestrel website report           website queries, clicks and content opportunities
kestrel website submit           send the sitemap to Google after publishing
kestrel website index            pages Google has not indexed, with a warning after 5 days
kestrel website ai               pages shown in Google's AI answers
kestrel content suggest          pages to improve and posts to write, from your data
kestrel content draft <keyword>  save a Markdown draft for a person to write and publish
kestrel daily                    sync, rank tracking and website checks, logged, for the schedule
kestrel schedule install         run `kestrel daily` every day (cron or Task Scheduler)
kestrel doctor                   check config, credentials and connectivity
```

`kestrel keywords research` uses official popularity when its credentials are set: Apple Ads on the App Store and Keyword Planner on Google, asked once per country and channel for every keyword. A keyword the service has a number for gets it, labeled official with its period; the others keep Kestrel's estimate. Either service is optional: without credentials research says so once and uses estimates, and when the service fails the error is listed and estimates are used. `--no-official` skips both. When popularity is official, the estimate is still measured and saved next to it, and `kestrel keywords calibration` compares the two (see docs/METRICS.md, section Popularity).

`kestrel sync` and `kestrel keywords track` are what runs every day. `kestrel daily` runs both (tracking only when some app has `track` keywords), appends their output to `~/.kestrel/logs/daily.log` (kept under 1 MB, with one older copy as `daily.log.1`), and saves how each run went to `~/.kestrel/status/<job>.json`, which `kestrel doctor` shows. `kestrel schedule install [--time 07:17]` runs it daily: a marked block in the user's crontab on macOS and Linux (other cron lines are left alone), or a Task Scheduler task running `~/.kestrel/kestrel-daily.cmd` on Windows. `schedule show` and `schedule remove` read and undo it, and `--dry-run` prints it to set up by hand. No process has to stay alive. Neither prompts, and a second run on the same day updates that day's rows. `keywords track` holds a lock file (`~/.kestrel/track.lock`, ignored after 2 hours) so two runs never overlap, and exits 1 only when every search failed.

`kestrel sync` downloads the last 7 days by default (`--days`, or `--from` and `--to`), since stores revise recent days. It runs each configured service on its own: a service whose credentials are missing is listed as skipped with the missing keys, a service that fails is listed as failed, and the others still run. Then it converts revenue to `report_currency`. It exits 1 only when no service succeeded. Files already imported (App Store report instances, Google Play files by generation) are not downloaded again.

```
# what `kestrel schedule install` adds to the crontab
# >>> kestrel (managed by "kestrel schedule", do not edit by hand)
17 7 * * * cd '/home/me/kestrel-config' && '/home/me/.pub-cache/bin/kestrel' '--config' '/home/me/kestrel-config/kestrel.yaml' 'daily' '--quiet' >/dev/null 2>&1
# <<< kestrel
```

With `website.sitemap` and the Search Console credentials set, `kestrel daily` also runs `kestrel website submit --if-changed`, which sends the sitemap only when a page was added, removed or got a new date, and `kestrel website index`. Without `website.sitemap` neither runs, so nothing is sent to Google unless you ask. `website index` asks about pages not indexed yet on every run and about indexed ones once a week, up to 500 per run (Google allows 2,000 a day). Missing pages show in the daily log and the run summary; they do not make the run fail.

`kestrel content suggest` and `kestrel content draft` read the database and local files only and make no network requests, except to Google Trends with `--trends`. With `website.draft_template`, the draft is that file with its placeholders filled in (`%keyword%`, `%title%`, `%slug%`, `%country%`, `%date%`, `%score%`, `%reason%`, `%source%`, `%trend%`, `%related%`, `%questions%`) and is named by its address, without the country. A draft is a Markdown file in `website.drafts_dir` with `status: draft` and `review: required` in its front matter, the data behind it, title ideas, an outline from related searches and a checklist. Kestrel writes no article text and has no way to publish: a person writes the post and publishes it with their own tools. An existing draft is never replaced without `--force`.

`kestrel report <app>` reads only the database. Every number carries its source and type (Official, Derived or Estimated) in every format, and estimated values are marked with `~` in the terminal.

### kestrel_app

Flutter desktop app for exploring the same data visually: keyword tables, ranking history charts, performance dashboards per app with date range and country filters, and the website's Search Console queries with content opportunities and content suggestions. Paid and free apps get different figures and charts, and estimated values carry a visible "Estimated" tag. The Settings page edits apps, countries, the report currency and the website, and connects services by saving their credentials (never showing them back) and signing in to Google. The Keywords page runs research and rank tracking, and the Performance and Website pages sync. It uses `~/.kestrel/kestrel.yaml` (or under `KESTREL_HOME`) and the same database as the CLI; `--config <path>` and `--database <path>` override them. The CLI looks for `kestrel.yaml` in the current folder, so give it `--config ~/.kestrel/kestrel.yaml` to share the app's. Saving rewrites the file without its comments, after copying a hand-written one to `kestrel.yaml.bak`. On macOS the app sandbox is off, since the app must use `~/.kestrel`.

## Storage

- **SQLite**, one file, through [drift](https://pub.dev/packages/drift) (works in pure Dart and in Flutter).
- Default location: `~/.kestrel/kestrel.db`, overridable in `kestrel.yaml`.
- Everything is stored with a date, so every metric has history.
- Raw responses from external services are kept for a limited time (useful to recompute metrics after a formula change and to debug a source that changed format).

Main tables:

| Table | Holds |
|---|---|
| `apps` | the apps from config: store ids, business model |
| `keywords` | keyword, country, channel |
| `keyword_snapshots` | popularity, difficulty, opportunity per day |
| `rankings` | position of an app for a keyword per day |
| `competitors` | top results per keyword per day |
| `keyword_relevances` | core, related or irrelevant, per app and keyword |
| `metadata_changes` | store metadata changes per app, with the day they went live |
| `store_metrics` | impressions, page views, downloads and installs per store, day, country and traffic source (empty source is the total) |
| `revenues` | units, gross and proceeds per store, day, country, kind (app, in-app, subscription) and currency, plus the amounts in the report currency |
| `ad_revenues` | AdMob earnings and impressions per day and country, original and converted |
| `subscription_metrics` | active, new, trial and cancelled subscriptions per store, day and country |
| `engagements` | DAU, WAU and MAU per day |
| `retentions` | GA4 cohort size and returning users on day 1, 7 and 30 |
| `acquisitions` | `first_open` per day, source, medium and campaign |
| `exchange_rates` | ECB rates per day, units per euro |
| `imported_files` | report files already imported, with their version |
| `campaigns` | campaign name per app, UTM source and medium, the links made for it |
| `campaign_results` | page views, downloads and revenue per campaign, store and day, original and converted |
| `reviews` | customer reviews per app and store: stars, text, the developer's answer |
| `search_queries` | Search Console impressions, clicks and position per property, query, page, country and day |
| `ai_search_pages` | impressions and clicks in Google's AI answers per property, page, country and day |
| `page_index_statuses` | what Google last said about each page of the sitemap |
| `sitemap_submissions` | when each sitemap was last sent to Google, and a hash of its pages |

## Configuration

`kestrel.yaml`, versioned in your own private repo or kept locally:

```yaml
report_currency: BRL
countries: [br, us]
app_store_provider_token: "000000"  # optional: the pt of App Store campaign links

apps:
  - id: interregnum-roguelike
    name: Interregnum Roguelike
    model: paid
    app_store_id: "0000000000"
    app_store_sku: ROGUE01          # optional: links in-app sales to the app
    play_package: com.example.roguelike
    seeds: [roguelike, card game, deckbuilder]
    track: [roguelike, card game]   # rankings recorded by `kestrel keywords track`

  - id: interregnum-classic
    name: Interregnum Classic
    model: free
    monetization: [ads, subscription]
    play_package: com.example.classic
    admob_app_ids: ["ca-app-pub-0000000000000000~0000000000"]
    ga4_property: "000000000"
    seeds: [card game, solitaire]

website:
  search_console_property: sc-domain:example.com
  sitemap: https://example.com/sitemap.xml  # optional: `kestrel daily` sends it when it changes and checks its pages
  drafts_dir: content/drafts         # optional: where `kestrel content draft` saves drafts
  draft_template: draft.md           # optional: your site's post format, see examples/draft-template.md
  posts_dirs: [content/blog]         # optional: posts already written, not suggested again
```

## Credentials

- Never in `kestrel.yaml`, never in the repository.
- MVP: a single file at `~/.kestrel/credentials.yaml`, created with permission `600`, read by both the CLI and the app.
- Later: the operating system keychain (macOS Keychain, Windows Credential Manager, libsecret on Linux), behind the same interface.
- `kestrel doctor` reports which credentials are missing or expired, without printing them.

Keys per service (each is needed only when an app in `kestrel.yaml` uses the service):

| Service | Keys |
|---|---|
| App Store Connect | `app_store_connect.issuer_id`, `key_id`, `private_key_path` (the `.p8` file), `vendor_number` (for sales and subscriptions) |
| Google Play Console | `google_play.service_account_path` (JSON key with read access to the bucket), `reports_bucket` (`pubsite_prod_rev_...`, with or without `gs://`) |
| AdMob | `admob.oauth_client_id`, `oauth_client_secret` (a "Desktop app" OAuth client), `publisher_id`, and `refresh_token`, stored by `kestrel auth admob` |
| Apple Ads (optional) | `apple_ads.client_id`, `team_id`, `key_id` (shown when you upload a public key in Apple Ads, Account Settings, API), `private_key_path` (the matching private key, as `openssl ecparam -genkey -name prime256v1 -noout` writes it, or PKCS#8), `ad_account_id` |
| Google Ads Keyword Planner (optional) | `google_ads.customer_id` (the Google Ads account, dashes allowed), `oauth_client_id`, `oauth_client_secret` (a "Desktop app" OAuth client in a Google Cloud project with Google Ads API access), and `refresh_token`, stored by `kestrel auth google-ads`. `login_customer_id` when access comes through a manager account. `developer_token` is no longer required by Google and is sent only if set. |
| Google Analytics | `google_analytics.service_account_path`, a service account added to the GA4 property as a Viewer |
| Google Search Console | `search_console.service_account_path`, a service account added as a user of the Search Console property. "Restricted" is enough to read; `kestrel website submit` needs "Full" |

## Integrations

| Service | Used for | Access | Status |
|---|---|---|---|
| App Store autocomplete | keyword discovery, popularity estimate | public search hints endpoint, country by storefront id | built |
| iTunes Search API | App Store competitors, difficulty | public API | built |
| Google Play autocomplete and search | keyword discovery, competitors | internal suggest RPC and data embedded in store pages, fragile | built |
| Google autocomplete | web keyword discovery | public endpoint | built |
| Apple Ads Platform API | official App Store search popularity (`search-term-popularity` insights, 1 to 100 across all genres, weekly) | your Apple Ads account, OAuth client credentials with an ES256 client secret | built, tested with responses written from Apple's documentation; not yet run against a real account |
| Google Ads API Keyword Planner | Google average monthly searches (`generateKeywordHistoricalMetrics`) and keyword ideas (`generateKeywordIdeas`) | your Google Ads account, OAuth refresh token, a Google Cloud project with Basic access or higher | built, tested with responses written from Google's documentation; not yet run against a real account |
| Google Trends | whether searches for a keyword rise or fall, related searches | endpoints of the Trends website, unofficial, fragile and rate limited; the official API is invite-only | built |
| App Store Connect API | impressions, page views, downloads by source, sales, subscriptions, customer reviews | API key (`.p8`), Analytics Reports API and sales reports | built, tested with fixtures written from Apple's documentation |
| Google Play Console | installs, store listing visitors and conversion, sales, subscriptions, reviews | reports exported to a Google Cloud Storage bucket, service account | built, tested with fixtures written from Google's documentation |
| AdMob API | ad revenue, impressions, eCPM | OAuth, installed-app flow on a loopback address | built, tested with fixtures written from Google's documentation |
| Google Analytics Data API | active users, retention, acquisition source (Firebase Analytics is a GA4 property) | service account | built, tested with fixtures written from Google's documentation |
| European Central Bank | exchange rates | public data API | built, tested with a recorded response |
| Google Search Console API | website queries, clicks, positions, AI answers, index status; receives the sitemap | service account | built, tested with fixtures written from Google's documentation |

"Not yet run against a real account" means the code follows the documentation but nobody has confirmed it with real credentials. Apple's Campaign Management API (v5) is retired on 26 January 2027, so Kestrel uses its replacement, the Apple Ads Platform API.

## Data source policy

- Respect each service: rate limiting, retries with backoff and caching are built into the HTTP layer, not left to each source.
- Public endpoints without an official API can change without notice. Their sources are isolated, covered by fixture tests, and marked as fragile in the docs.
- Every number in a report says where it came from and whether it is official or estimated.

## Testing

- Real responses saved as fixtures under `test/fixtures/`, so tests run offline and show quickly when a service changes its format. `dart run tool/record_fixtures.dart` in `kestrel_core` records them again.
- Metric formulas tested with small, hand-checked examples.
- No test hits the network by default. A separate, opt-in suite checks live endpoints.

## Distribution

- `kestrel_cli` on pub.dev: `dart pub global activate kestrel_cli`.
- `kestrel_app` as release builds on GitHub Releases for macOS, Linux and Windows.
- Homebrew formula later.
