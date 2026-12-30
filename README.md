<p align="center">
  <img src="assets/logo.svg" width="160" alt="Kestrel logo">
</p>

<h1 align="center">Kestrel</h1>

<p align="center">
  Open-source ASO and SEO toolkit in Dart.<br>
  Research keywords across the App Store, Google Play and Google Search, track rankings,
  and measure how your apps and campaigns perform. No subscriptions.
</p>

---

> **Status:** Phase 0 (foundations) and keyword research from Phase 1 are in place. Code lands phase by phase.
> Read [Architecture](docs/ARCHITECTURE.md) and [Metrics](docs/METRICS.md) for the details.

## Why

Big apps own the top of the store search results. They have the reviews, the downloads and the budget. Indie developers need two things to compete:

1. **The right keywords in the stores**, the ones with real demand and weak competition.
2. **Visibility outside the stores**, through a website that ranks on Google and shows up in AI answers.

The tools that do this well are paid subscriptions, and each one covers only part of the picture. Kestrel brings it together in one tool you run yourself, using free and public data sources.

The name comes from the kestrel, a small falcon that hovers in place over a field, watching, until it spots what it is looking for.

## What it will do

- **Keyword research** for the App Store, Google Play and Google Search: popularity, difficulty and an opportunity score per channel.
- **Ranking tracking** for your own apps on the keywords you choose, over time.
- **App performance** for paid apps and for free apps with ads and subscriptions: impressions, conversion and downloads by source from the stores, ad revenue from AdMob, subscriptions from the stores, and retention from Firebase Analytics.
- **Campaign tracking** with generated App Store campaign links and UTM links, so you can see which post, video or partner actually brought installs.
- **Website search data** from Google Search Console.
- **Reports** that put all of the above in one place.

## Roadmap

### Phase 0: Foundations
- [x] Monorepo with pub workspaces: `kestrel_core`, `kestrel_cli`, `kestrel_app` (Flutter desktop)
- [x] Storage for history (local first)
- [x] Configuration for apps, countries and credentials

### Phase 1: Keyword research
- [x] Autocomplete expansion on the App Store, Google Play and Google
- [x] Difficulty from the top results of each store
- [x] Estimated popularity, then official App Store popularity through Apple Ads (optional)
- [x] Google Keyword Planner integration (optional)
- [x] Reports in the terminal, HTML, CSV and JSON

### Phase 2: History and rankings
- [x] Save every analysis
- [x] Track where your apps rank for chosen keywords
- [x] Compare rankings before and after a metadata change
- [x] Keyword table and ranking history chart in the desktop app

### Phase 3: App performance
- [x] App Store Connect API: impressions, page views, downloads, sales, subscriptions
- [x] Google Play Console reports: visitors, installs, sales, subscriptions
- [x] AdMob API: ad revenue
- [x] Google Analytics Data API (Firebase Analytics): active users, retention, acquisition
- [x] Currency conversion with ECB rates
- [x] `kestrel sync` and `kestrel report`
- [x] Desktop app dashboards (macOS, Linux, Windows)

### Phase 4: Campaigns
- [x] Generate tracked links (`ct=` for the App Store, UTM for Google Play)
- [x] Results per campaign

### Phase 5: Website
- [x] Google Search Console data
- [x] Keyword research for content and blog posts
- [x] Google Trends, and drafts in your website's own format
- [x] Sitemap submission, indexed pages and Google AI answers

### Phase 6: Automation
- [x] Scheduled runs
- [x] Content suggestions and draft posts for human review

### Phase 7: Official popularity
- [x] Apple Ads search popularity and Keyword Planner search volume replace the estimate when set up
- [x] Calibration data: the estimate is kept next to every official number
- [ ] Validate both with real accounts

## Principles

- **Free to run.** Public endpoints and your own developer accounts. No paid APIs required.
- **Your data stays with you.** Kestrel runs on your machine or your own server.
- **Honest numbers.** Estimates are labeled as estimates, and every metric says where it came from.
- **People publish.** Kestrel suggests and drafts; it never posts anything on its own.
- **Dart all the way.** One core library shared by the CLI and the Flutter desktop app.

## Try it

```sh
dart run packages/kestrel_cli/bin/kestrel.dart keywords research "card game" --country br
```

Popularity and difficulty are Kestrel's estimates and are labeled as such. Add `--format html -o report.html` for a sortable report, or `--app <id>` to use an app's seeds and relevance from `kestrel.yaml`.

## Development

Requires Flutter (stable), which includes Dart.

```sh
flutter pub get                                      # whole workspace
dart run packages/kestrel_cli/bin/kestrel.dart init  # try the CLI
(cd packages/kestrel_core && dart test)
(cd packages/kestrel_cli && dart test)
(cd apps/kestrel_app && flutter test && flutter run -d linux)
```

CI runs code generation, formatting, `dart analyze` and every test suite on each pull request, then builds the desktop app for macOS.

## License

[MIT](LICENSE)
