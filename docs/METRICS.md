# Metrics

How every number in Kestrel is calculated. Formulas are discussed and agreed here before they are coded. When a formula changes, this file changes in the same pull request.

Each metric is marked:

- **Official**: reported by the store or service itself.
- **Derived**: calculated from official numbers.
- **Estimated**: Kestrel's own approximation. Reports always label these.

## 1. Keywords

All keyword metrics are per keyword, per country, per channel (App Store, Google Play, Google), per day.

### Popularity (0 to 100)

| Channel | Source | Type |
|---|---|---|
| App Store | Apple Ads search popularity, 1 to 100 (below) | Official, when Apple Ads is set up and lists the term |
| Google | Keyword Planner average monthly searches, mapped to 0 to 100 on a log scale (below) | Official, when Google Ads is set up |
| App Store, Google Play, Google | Autocomplete depth (below) | Estimated, for everything else |

**Autocomplete depth.** Type the keyword one character at a time and record the first prefix length at which it appears in the suggestions, and its position in that list.

```
depth     = characters typed until the keyword appears (null if never)
position  = its index in the suggestion list at that moment (0 = first)
length    = characters in the keyword

popularity = clamp(100 × (1 − (depth − 1) / length) − 2 × position, 5, 100)
popularity = 5 when depth is null
```

Prefixes that end in a space are skipped (they suggest the same as without the space), but the space still counts as a typed character. Keywords are compared in lower case with single spaces.

**Apple Ads.** `searchPopularity1to100` from the Apple Ads Platform API search term popularity insights: Apple's score across all genres in the country, 100 the most searched. Kestrel asks for the last four complete Sunday to Saturday weeks (UTC) and keeps each term's latest week; the source names that week. If a row has only the 1 to 5 tier, popularity is tier × 20. Apple lists only terms with enough searches, so a term it leaves out keeps the estimate.

**Keyword Planner.** Average monthly searches over the last 12 months in the country, all languages, on Google Search:

```
popularity = clamp(round(20 × log10(searches + 1)), 0, 100)
```

10 searches a month is 21, 100 is 40, 1,000 is 60, 10,000 is 80, and 100,000 or more is 100. The number of searches is shown next to it. Google rounds these volumes, so treat close numbers as equal.

**Calibration.** When popularity is official, the autocomplete estimate is still measured and saved with it. `kestrel keywords calibration` shows, per channel: how many keywords have both, rank correlation (Spearman: does a higher estimate mean a higher official number?), linear correlation (Pearson), the average difference in points, the least squares line `official ≈ a × estimate + b`, and the mean official popularity per estimate range of 20. Google Play has no official number, so a calibration found on the App Store is the best guide for it. The formula stays as it is until there are at least 30 keywords per channel.

### Difficulty (0 to 100), stores only

Based on the top 10 results for the keyword.

```
strength_i  = clamp(log10(ratings_i + 1) / 6, 0, 1)     1,000,000 ratings = 1
strength    = average of strength_i
title_match = share of the top 10 whose title contains every word of the keyword

difficulty  = round(100 × (0.7 × strength + 0.3 × title_match))
```

Fewer than 10 results are averaged over what exists; no results means difficulty 0. Title match ignores case and punctuation. On Google Play the ratings count comes from each app's details page, cached for a week.

Type: Estimated. Open questions: weight app age and recent update date; use installs on Google Play instead of ratings.

### Relevance

Set by you per keyword and app: `core`, `related` or `irrelevant`. A popular, easy keyword that has nothing to do with the app is not an opportunity. Kestrel suggests, you decide.

The suggestion is `core` when the keyword contains every word of one of the app's seeds, and `related` when it shares a word of three or more letters with the seeds or the app name. Kestrel never suggests `irrelevant`, so nothing is hidden without your say.

### Opportunity (0 to 100)

```
opportunity = popularity × (100 − difficulty) / 100
```

On Google, where there is no difficulty yet, opportunity equals popularity. Keywords marked `irrelevant` are hidden from opportunity lists.

### Ranking

Position of your app in the store search results for a keyword, 1 to 200, or "not ranked". Type: Official (observed from public search results).

- **App Store:** the order of the iTunes Search API, which returns up to 200 results. It is close to, but not always the same as, the order in the App Store app.
- **Google Play:** the order of the store search page, which shows about 30 to 50 apps. "Not ranked" there means "not in the first results shown", so each ranking stores how deep it searched (`searched_depth`).
- Recorded once per day per app, keyword, country and store. A second run on the same day replaces that day's value.

### Ranking change around a metadata change

For a recorded change on day D and a window of N days: the average position over the N days before D, against the average over the N days from D on (a store update can go live on the day it is approved). Averages count only the days the app was ranked; the report also shows how many days it was ranked out of the days with data. Positive change means the app moved up.

## 2. Store performance

Per app, per country, per day, per traffic source where the store provides it (search, browse, web referrer, app referrer, campaign).

| Metric | App Store | Google Play | Type |
|---|---|---|---|
| Impressions | Impressions | not available | Official |
| Page views | Product page views (unique devices) | Store listing visitors | Official |
| Downloads | First-time downloads | Store listing acquisitions | Official |
| Conversion rate | downloads / page views | acquisitions / visitors | Derived |
| Installs | not available | Installs from every source, by country | Official |

Sources: the App Store Connect Analytics Reports API (App Store Discovery and Engagement, App Downloads) and the Google Play statistics files exported to Cloud Storage (store performance by country and by traffic source, installs by country). Traffic sources are stored per source, and a total row per country and day carries the funnel. Google Play reports source totals without a country, stored under country `zz`.

## 3. Revenue

All revenue is stored in the original currency and converted to `report_currency` using the daily exchange rate of the day of the transaction. Store fees are kept separately so gross and net can both be shown.

**Exchange rates.** Kestrel uses the euro reference rates of the European Central Bank (`data-api.ecb.europa.eu`): free, no account, published once per working day around 16:00 CET, and what most accounting uses. A conversion between two currencies goes through the euro. Weekends and holidays use the last publication up to 7 days earlier. Rates are cached per day in the `exchange_rates` table and only missing days are fetched. The ECB covers about 30 currencies; an amount in any other currency keeps its original value, has no converted value, is left out of money totals, and the report says how many rows that affects.

**Store fees.** App Store sales reports give proceeds per unit, so App Store net revenue is Official. Google Play sales reports give the charged price only, so Google Play net revenue is gross × 0.85, labeled Estimated (the 15% fee applies to the first USD 1M a year and to subscriptions; larger developers pay more).

### Paid apps

| Metric | Definition | Type |
|---|---|---|
| Units | paid downloads | Official |
| Gross revenue | units × price paid | Official |
| Net revenue | gross revenue − store fees | Official on the App Store, Estimated on Google Play |
| Purchase conversion | units / page views | Derived |

### Free apps: ads

| Metric | Definition | Type |
|---|---|---|
| Ad revenue | estimated earnings from AdMob, in the AdMob account currency | Official (AdMob estimate) |
| Impressions | ad impressions | Official |
| eCPM | ad revenue / impressions × 1,000 | Derived |
| Ad ARPDAU | ad revenue / daily active users | Derived |

### Free apps: subscriptions

| Metric | Definition | Type |
|---|---|---|
| New subscriptions | started subscriptions (trials counted separately) | Official |
| New trials | started free trials (App Store subscription events) | Official |
| Trial conversion | trials converted to paid in the period / trials started in the period | Estimated |
| Active subscriptions | paying subscriptions at the end of the day | Official |
| Churn | subscriptions cancelled or expired in the period / active at the start | Derived |
| Subscription revenue | gross and net, as for paid apps | Official |

### Combined, free apps

```
ARPDAU      = (ad revenue + subscription revenue) / daily active users
revenue per install (30 days) = revenue from users installed in a period, over their first 30 days / installs in that period
```

Revenue per install needs revenue tied to install date, which only analytics events can give. First version: approximate with the period's revenue over the period's installs, labeled Estimated.

Trial conversion is Estimated because neither store reports when a trial ends: trials started late in a period convert in the next one. Over several weeks the two counts line up.

## 4. Engagement (Firebase Analytics / GA4)

| Metric | Definition | Type |
|---|---|---|
| DAU, WAU, MAU | `activeUsers`, `active7DayUsers` and `active28DayUsers` per day; GA4's month is 28 days | Official |
| Retention D1, D7, D30 | share of users who return 1, 7 and 30 days after first open | Official (GA4 cohorts) |

GA4 figures are per app, not per country. A cohort's day N stays empty until day N is complete, so recent cohorts fill in over later syncs.
| Acquisition source | source and campaign of `first_open` | Official |

## 5. Campaigns

Each campaign gets a name and tracked links. The name is both the App Store campaign token and the Google Play `utm_campaign`, so one campaign joins across stores. Names have 1 to 40 characters (Apple's limit): letters, digits, dot, dash and underscore.

- **App Store:** `https://apps.apple.com/app/id<ID>?pt=<provider token>&ct=<campaign>&mt=8`. The provider token is the account's, from App Store Connect (Analytics, Acquisition, Campaigns), set as `app_store_provider_token` in `kestrel.yaml`. App Store Connect reports page views and first-time downloads per campaign in its detailed analytics reports.
- **Google Play:** `https://play.google.com/store/apps/details?id=<package>&referrer=utm_source%3D<source>%26utm_medium%3D<medium>%26utm_campaign%3D<campaign>`. Google Play passes the referrer to the app on install, and Firebase Analytics attributes the user to the campaign (GA4 `firstUserCampaignName`).

| Metric | App Store | Google Play | Type |
|---|---|---|---|
| Page views | product page views (unique devices), detailed discovery report | not available | Official |
| Downloads | first-time downloads, detailed downloads report | first opens (GA4 new users on Android) | Official |
| Conversion | downloads / page views | not available | Derived |
| Revenue | campaign downloads × App Store revenue per first-time download in the period | GA4 total revenue of the users the campaign brought | Estimated on the App Store, Official on Google Play |

Apple does not report revenue per campaign, hence the estimate. Apple also leaves out detailed report rows under its privacy thresholds, so small campaigns read lower than they are. Kestrel reads the detailed reports only for apps with at least one saved campaign, since they are large; campaign names found there that Kestrel did not make are still reported, marked `*`. GA4 rows are per user's first campaign, so revenue keeps accruing to a campaign after the period it ran.

## 6. Website (Search Console)

`kestrel sync` stores, per query, page, country and day: impressions, clicks and average position, from the Search Console API (`searchAnalytics.query`, search type web, dimensions date, query, page and country). Type: Official. Days in the sync window are replaced, since Search Console revises recent days, and its data comes 2 to 3 days late. Search Console leaves anonymized queries out of query rows, so totals read lower than in Search Console itself.

| Metric | Formula | Type |
|---|---|---|
| Impressions, clicks | sum over the period, pages and countries | Official |
| CTR | clicks / impressions | Derived |
| Position | average of the stored positions, weighted by impressions | Derived |
| Top page | the page with the most clicks, then impressions, for the query | Derived |

### Content opportunity

A query people see your site for but rarely click: a page worth writing or rewriting.

```
site CTR            = clicks / impressions over every query in the period (and country)
content opportunity = impressions ≥ 50 and (clicks = 0 or CTR < site CTR / 2)
```

`kestrel website report --opportunities` lists them (`--min-impressions` changes the 50).

### Indexed pages

`kestrel website index` reads `website.sitemap` and asks the URL Inspection API about each page. Type: Official. It describes the version in Google's index, not the live page.

| State | Rule |
|---|---|
| Indexed | Google's verdict is `PASS` |
| Missing | any other verdict, 5 days or more after the page appeared (`--grace` changes the 5) |
| Waiting | any other verdict, on a newer page |
| Not checked | Google was not asked yet |

A page appeared at the earliest of the dates the sitemap gave it and the first time Kestrel saw it.

### AI answers

`kestrel sync` also stores impressions and clicks per page, country and day with the scope `generativeAi` (search type web): Google's AI Overviews and AI Mode. Type: Official. Data starts on 2026-05-18. Google gives no queries and no position for it, and the normal web numbers already include it, so never add the two. It covers Google only, not ChatGPT, Claude or Perplexity. `kestrel website ai` also lists the indexed pages that no AI answer showed in the period.

### Keyword research for website content

Research on the Google channel uses Google autocomplete for popularity (section 1) and, when `kestrel.yaml` has a website, the last 28 days of stored Search Console data (ending on the last stored day) in the same country:

- Search Console queries that contain every word of a seed join the keywords, up to `--limit` of them, most impressions first.
- Every Google keyword shows the website's impressions, CTR and position for that exact query, with the content opportunity mark.

- With Google Ads set up, Keyword Planner ideas for the seeds join too, up to `--limit` of them, most searched first. They may share no word with a seed. Popularity then comes from Keyword Planner (section 1). This path is still to validate with a real account.

### Search trend

`kestrel keywords trends` and `--trends` on the content commands ask Google Trends for the last 12 months, one keyword at a time. Type: Derived, from an unofficial source.

```
change = average of the last 13 complete weeks / average of the 13 before − 1
rising: change ≥ 20%    falling: change ≤ −20%    otherwise steady
```

A week without enough searches counts as 0. When fewer than half of the weeks in either period have data, the trend is "too few searches", which is common for long keywords. Google scales each keyword to its own best week, so the numbers do not compare two keywords, and seasons move them too. The trend is shown to help choose and does not change any score.

## 7. Content suggestions

`kestrel content suggest` turns data Kestrel already has into a short list of pages to improve and posts to write, for a person to judge. Type: Derived.

| Kind | When | Score |
|---|---|---|
| Improve page | a Search Console content opportunity (section 6) at position 10.5 or better: the page shows up on page one and is not chosen | 25 × log10(impressions), 0 to 100 |
| New post | a content opportunity at a position worse than 10.5 | 25 × log10(impressions), 0 to 100 |
| New post | a Google keyword from research with opportunity 30 or more that the website has no Search Console impressions for | the keyword's opportunity |

Search Console data is the last 28 stored days. Keywords marked `irrelevant` for any app are left out. A keyword appears once per country, with its best suggestion.

Keywords one page would answer become one suggestion: the best score leads and the others are listed as "also answers". To compare two keywords, Kestrel drops accents and filler words (how, many, quantos, de...) and folds simple plurals. They are the same topic when the remaining words are equal, when one keyword has all the words of the other and they share two or more, or when they share at least 60% of all their words.

Posts in `website.posts_dirs` and saved drafts count as written, by the `keyword` in their front matter (else the title, else the file name). A new post on the same topic is not suggested; if Search Console already shows impressions for it, it becomes "Improve page" for that post.

A draft (`kestrel content draft <keyword>`) lists the related searches Kestrel knows: Search Console queries and researched keywords that contain every word of the keyword or are the same topic, most impressions first. Those that start with a question word (how, what, why, como, qual...) become FAQ headings, the others outline sections.

## Open questions

1. Calibration of autocomplete popularity against Apple Ads and Keyword Planner: data is now collected, the formula changes once there is enough.
2. Difficulty weights, and installs vs ratings on Google Play.
3. ~~Exchange rate source for currency conversion.~~ Answered: ECB reference rates, see Revenue.
4. How far back each service lets us import history on the first sync.
