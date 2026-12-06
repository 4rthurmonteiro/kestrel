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

> **Status:** early planning. The roadmap below is the plan; code lands phase by phase.

## Why

Big apps own the top of the store search results. They have the reviews, the downloads and the budget. Indie developers need two things to compete:

1. **The right keywords in the stores**, the ones with real demand and weak competition.
2. **Visibility outside the stores**, through a website that ranks on Google and shows up in AI answers.

The tools that do this well are paid subscriptions, and each one covers only part of the picture. Kestrel brings it together in one tool you run yourself, using free and public data sources.

The name comes from the kestrel, a small falcon that hovers in place over a field, watching, until it spots what it is looking for.

## What it will do

- **Keyword research** for the App Store, Google Play and Google Search: popularity, difficulty and an opportunity score per channel.
- **Ranking tracking** for your own apps on the keywords you choose, over time.
- **App performance** from App Store Connect and Google Play Console: impressions, conversion and downloads by source.
- **Campaign tracking** with generated App Store campaign links and UTM links, so you can see which post, video or partner actually brought installs.
- **Website search data** from Google Search Console.
- **Reports** that put all of the above in one place.

## Roadmap

### Phase 0: Foundations
- [ ] Project structure (Dart CLI, core library)
- [ ] Storage for history (local first)
- [ ] Configuration for apps, countries and credentials

### Phase 1: Keyword research
- [ ] Autocomplete expansion on the App Store, Google Play and Google
- [ ] Difficulty from the top results of each store
- [ ] Estimated popularity, then official App Store popularity through Apple Search Ads
- [ ] Google Keyword Planner integration
- [ ] Reports in the terminal, HTML, CSV and JSON

### Phase 2: History and rankings
- [ ] Save every analysis
- [ ] Track where your apps rank for chosen keywords
- [ ] Compare rankings before and after a metadata change

### Phase 3: App performance
- [ ] App Store Connect API
- [ ] Google Play Console reports

### Phase 4: Campaigns
- [ ] Generate tracked links (`ct=` for the App Store, UTM for Google Play)
- [ ] Results per campaign

### Phase 5: Website
- [ ] Google Search Console data
- [ ] Keyword research for content and blog posts

### Phase 6: Automation
- [ ] Scheduled runs
- [ ] Content suggestions and draft posts for human review

## Principles

- **Free to run.** Public endpoints and your own developer accounts. No paid APIs required.
- **Your data stays with you.** Kestrel runs on your machine or your own server.
- **Honest numbers.** Estimates are labeled as estimates, and every metric says where it came from.
- **Dart all the way.** One language from the CLI to a future Flutter dashboard.

## License

[MIT](LICENSE)
