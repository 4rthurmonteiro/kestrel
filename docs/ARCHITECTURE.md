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
├── sources/        one folder per external service (see Integrations)
├── metrics/        formulas from docs/METRICS.md
├── jobs/           collection jobs: keywords, rankings, performance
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
kestrel metadata record <app>    record a title, subtitle or keywords change
kestrel metadata compare <n>     compare rankings before and after a change
kestrel sync                     pull performance data from every connected service
kestrel report [app]             build a report
kestrel campaign link <name>     generate tracked store links
kestrel doctor                   check config, credentials and connectivity
```

`kestrel sync` is what a daily cron job (or Task Scheduler on Windows) runs. No process has to stay alive. Until it exists, schedule `kestrel keywords track`: it never prompts, a second run on the same day updates that day's rows, and a lock file (`~/.kestrel/track.lock`, ignored after 2 hours) stops two runs from overlapping. It exits 1 only when every search failed.

```
# crontab: every day at 07:17
17 7 * * * cd ~/kestrel-config && kestrel keywords track --quiet >> ~/.kestrel/track.log 2>&1
```

### kestrel_app

Flutter desktop app for exploring the same data visually: keyword tables, ranking history charts, performance dashboards per app. It reads the same database as the CLI, at `~/.kestrel/kestrel.db` (or under `KESTREL_HOME`). When `kestrel.yaml` sets `storage.database`, start it with `--database <path>`. On macOS the app sandbox is off, since the app must read `~/.kestrel`.

## Storage

- **SQLite**, one file, through [drift](https://pub.dev/packages/drift) (works in pure Dart and in Flutter).
- Default location: `~/.kestrel/kestrel.db`, overridable in `kestrel.yaml`.
- Everything is stored with a date, so every metric has history.
- Raw responses from external services are kept for a limited time (useful to recompute metrics after a formula change and to debug a source that changed format).

Main tables (first draft):

| Table | Holds |
|---|---|
| `apps` | the apps from config: store ids, business model |
| `keywords` | keyword, country, channel |
| `keyword_snapshots` | popularity, difficulty, opportunity per day |
| `rankings` | position of an app for a keyword per day |
| `competitors` | top results per keyword per day |
| `keyword_relevances` | core, related or irrelevant, per app and keyword |
| `metadata_changes` | store metadata changes per app, with the day they went live |
| `store_metrics` | impressions, page views, downloads, by source, per day |
| `revenue` | sales, subscriptions and ad revenue per day, per country, in original currency and in the report currency |
| `engagement` | active users and retention per day |
| `campaigns` | campaign name, links, tokens |
| `campaign_results` | page views, downloads and revenue per campaign per day |

## Configuration

`kestrel.yaml`, versioned in your own private repo or kept locally:

```yaml
report_currency: BRL
countries: [br, us]

apps:
  - id: interregnum-roguelike
    name: Interregnum Roguelike
    model: paid
    app_store_id: "0000000000"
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
```

## Credentials

- Never in `kestrel.yaml`, never in the repository.
- MVP: a single file at `~/.kestrel/credentials.yaml`, created with permission `600`, read by both the CLI and the app.
- Later: the operating system keychain (macOS Keychain, Windows Credential Manager, libsecret on Linux), behind the same interface.
- `kestrel doctor` reports which credentials are missing or expired, without printing them.

## Integrations

| Service | Used for | Access | Status |
|---|---|---|---|
| App Store autocomplete | keyword discovery, popularity estimate | public search hints endpoint, country by storefront id | built |
| iTunes Search API | App Store competitors, difficulty | public API | built |
| Google Play autocomplete and search | keyword discovery, competitors | internal suggest RPC and data embedded in store pages, fragile | built |
| Google autocomplete | web keyword discovery | public endpoint | built |
| Apple Search Ads | official App Store keyword popularity | your account | to validate |
| Google Ads Keyword Planner | Google search volume | Google Ads API, developer token | to validate |
| App Store Connect API | impressions, page views, downloads by source, sales, subscriptions, campaigns | API key (`.p8`) | to build |
| Google Play Console | installs, store listing visitors and conversion, sales, subscriptions | reports exported to a Google Cloud Storage bucket, service account | to build |
| AdMob API | ad revenue, impressions, eCPM | OAuth | to build |
| Google Analytics Data API | active users, retention, acquisition source (Firebase Analytics is a GA4 property) | service account | to build |
| Google Search Console API | website queries, clicks, positions | service account | to build |

"To validate" means the access path still has to be confirmed in practice before it goes into a phase plan.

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
