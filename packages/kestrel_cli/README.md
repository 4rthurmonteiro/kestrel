# kestrel_cli

The `kestrel` command line interface.

```sh
kestrel init      # create kestrel.yaml and ~/.kestrel/credentials.yaml
kestrel doctor    # check config, credentials, storage and connectivity

kestrel keywords research "card game" --country br,us
kestrel keywords research --app my-app --format html -o report.html
kestrel keywords relevance set my-app irrelevant "card game free"
kestrel keywords relevance list my-app
kestrel keywords track                     # rankings for every app's `track` keywords
kestrel keywords track --app my-app --json
kestrel keywords trends "card game" --country br   # rising or falling, from Google Trends
kestrel keywords calibration               # estimate vs Apple Ads and Keyword Planner

kestrel metadata record my-app --note "New subtitle" --store app-store --date 2026-12-01
kestrel metadata list
kestrel metadata compare 1 --window 14

kestrel auth admob                         # sign in to AdMob once, in a browser
kestrel auth google-ads                    # sign in to Google Ads, for Keyword Planner
kestrel sync                               # last 7 days from every configured service
kestrel sync --app my-app --from 2026-11-01 --to 2026-11-30
kestrel report my-app                      # last 30 days
kestrel report my-app --days 90 --country br,us --format html -o performance.html

kestrel campaign link my-app black-friday --source instagram --medium social
kestrel campaign list
kestrel campaign report my-app --days 60
kestrel campaign delete my-app black-friday

kestrel website report                     # last 28 days of Search Console data
kestrel website report --opportunities --country br
kestrel keywords research "card game" --channel google --country br

kestrel content suggest                    # pages to improve and posts to write
kestrel content suggest --country br --trends   # with Google Trends for each one
kestrel content draft "card game rules" --country br
kestrel content list

kestrel schedule install --time 07:17      # cron on macOS and Linux, Task Scheduler on Windows
kestrel schedule show
kestrel schedule remove
kestrel daily                              # what the schedule runs: sync, then keywords track
```

`schedule install` runs `kestrel daily` every day. Its output goes to
`~/.kestrel/logs/daily.log`, and `kestrel doctor` shows how the last run of
`daily`, `sync` and `keywords track` went. Nothing stays running between
runs, and `--dry-run` prints the schedule to set it up by hand.

`content suggest` reads only saved data, unless `--trends` is given: Search Console content opportunities
and Google keywords the website gets no impressions for. `content draft`
saves a Markdown outline marked `status: draft` for you to write and publish
yourself. Kestrel never publishes.

`campaign link` prints an App Store link (`pt` and `ct`) and a Google Play
link (UTM parameters in `referrer`) and saves the campaign. App Store links
need `app_store_provider_token` in kestrel.yaml. After `kestrel sync`,
`campaign report` shows page views, downloads, conversion and revenue per
campaign; App Store revenue per campaign is an estimate, labeled so.

`website report` shows the website's Search Console queries with impressions,
clicks, CTR and position, and marks content opportunities: queries with many
impressions and few clicks. Keyword research on the Google channel adds the
website's Search Console queries that contain a seed, with the same figures.

`sync` is meant for a daily cron job too. Each service runs on its own: one
that is not configured is listed as skipped with the missing credential keys,
one that fails is listed as failed, and the rest still run. It exits 1 only
when no service succeeded. `report` reads the database only, and labels each
number with its source and whether it is official, derived or estimated.

`keywords track` is meant for a daily cron job: it never prompts, is safe to
run twice in a day, and refuses to overlap with another run.

`keywords research` options: `--channel app-store,google-play,google`,
`--limit` (keywords per country and channel, default 20), `--alphabet`
(expand each seed with a to z, slower), `--format terminal|html|csv|json`,
`--output <file>`, `--quiet`, `--no-official`. Responses are cached for a day in
`~/.kestrel/cache/`, so a second run is fast. With `apple_ads.*` or
`google_ads.*` credentials set, popularity on the App Store or Google is
official where the service has a number; the rest stays estimated.

Global options: `--config <path>` (default `kestrel.yaml`), `--version`.
Set `KESTREL_HOME` to use a folder other than `~/.kestrel`.

From the repository:

```sh
dart run packages/kestrel_cli/bin/kestrel.dart doctor
```
