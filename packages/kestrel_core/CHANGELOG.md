## Unreleased

- `GoogleTrendsSource`: trend and related searches per keyword, from the endpoints of the Trends website.
- `KeywordPlannerSource.ideas` (`generateKeywordIdeas`), behind `KeywordIdeaSource`. `KeywordResearch` adds the ideas on Google.
- `ContentPlanner` joins keywords one page would answer and skips posts that exist (`sameTopic`, `readExistingPosts`).
- `fillDraftTemplate` and config `website.draft_template` and `website.posts_dirs`.

## 0.8.0

- Official popularity: `AppleAdsPopularitySource` (Apple Ads Platform API search term popularity, 1 to 100) and `KeywordPlannerSource` (Google Ads API average monthly searches, on a log scale), behind `PopularitySource`. `KeywordResearch` uses them when given, keeps the estimate next to each official number, and falls back to estimates when a service fails. Responses in tests are synthetic, written from Apple's and Google's documentation.
- `AppleAdsTokens`: ES256 client secret and client credentials exchange. EC keys are read in SEC1 form too.
- `OfficialPopularitySources.build` reads the `apple_ads.*` and `google_ads.*` credentials. The `apple_search_ads.*` keys are now `apple_ads.*`, with `ad_account_id`; `google_ads.developer_token` is optional.
- Calibration: `calibrationPairs`, `summarizeCalibration` and `renderCalibration`.
- Research reports show official sources, the estimate and monthly searches.
- Schema v7: `keyword_snapshots.estimated_popularity` and `search_volume`.

## 0.7.0

- Automation: `ScheduleTime`, crontab block and Task Scheduler helpers, `RunStatusStore` and `RunLog`. `Doctor` reports the last scheduled runs.
- `ContentPlanner` suggestions from Search Console opportunities and Google keyword gaps, with renderers, and `buildContentDraft` for Markdown drafts marked for review.
- Config: optional `website.drafts_dir`.
- `PerformanceSyncJob` skips currency conversion when no service ran.

## 0.6.0

- `SearchConsoleSync`: website impressions, clicks and positions per query, page, country and day, from the Search Console API. Fixture is synthetic, written from Google's documentation.
- `SearchConsoleReport` with CTR, weighted position, top page and content opportunities, in terminal, HTML, CSV and JSON.
- Keyword research on Google adds Search Console queries that contain a seed, and shows website figures per keyword in every report format.
- Schema v6: `search_queries`.

## 0.5.0

- Campaigns: `CampaignLinks` for App Store (`pt`, `ct`) and Google Play (UTM referrer) links, saved campaigns and results per campaign, store and day.
- App Store Connect detailed analytics reports give page views and downloads per campaign, for apps with saved campaigns. Report segments of one day are now added up before saving.
- GA4 gives first opens and revenue per first-user campaign on Android.
- `CampaignReport` with conversion and revenue, estimated on the App Store, in terminal, HTML, CSV and JSON.
- Schema v5: `campaigns` and `campaign_results`. Config: optional `app_store_provider_token`.

## 0.4.0

- App performance sources: App Store Connect analytics reports, sales and subscription reports; Google Play Console reports from Cloud Storage; AdMob network reports; GA4 active users, retention and `first_open` acquisition. Fixtures for these are synthetic, written from the services' documentation.
- Auth: ES256 and RS256 JWTs, Google service accounts, OAuth refresh tokens and the installed-app flow with PKCE.
- Currency conversion with ECB reference rates, cached per day.
- `PerformanceSyncJob`, `ConfiguredSyncs`, `PerformanceReport` with terminal, HTML, CSV and JSON rendering, and daily series for charts.
- Schema v4: store metrics, revenues, ad revenues, subscriptions, engagement, retention, acquisitions, exchange rates and imported files.
- Config: optional `app_store_sku`. Credentials: `app_store_connect.vendor_number`.

## 0.3.0

- Rank tracking: `RankTracker`, `RankingSource` for the App Store and Google Play, and `track` keywords per app in config.
- History queries: keyword overview with the latest metrics, ranking and relevance, ranking and snapshot history.
- Metadata changes and the ranking comparison around them.
- Schema v3: `rankings.searched_depth` and `metadata_changes`.

## 0.2.0

- Keyword research: App Store, Google Play and Google sources, popularity, difficulty and opportunity, seed expansion, relevance, and reports in terminal, HTML, CSV and JSON.
- Schema v2: keyword relevance.

## 0.1.0

- Config, credentials, storage, HTTP layer and doctor checks.
