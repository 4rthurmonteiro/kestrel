## Unreleased

- `kestrel keywords trends`, and `--trends` on `content suggest` and `content draft`.
- `content suggest` joins similar keywords and skips posts in `website.posts_dirs`.
- `content draft` uses `website.draft_template` when set, and warns when a similar post exists.

## 0.8.0

- `keywords research` uses official popularity when set up: Apple Ads on the App Store, Keyword Planner on Google. `--no-official` uses estimates only.
- `kestrel keywords calibration` compares the estimate with official numbers.
- `kestrel auth google-ads` signs in to Google Ads.

## 0.7.0

- `kestrel daily`, `kestrel schedule install`, `show` and `remove`.
- `kestrel content suggest`, `draft` and `list`.
- `sync` and `keywords track` save their last run for `kestrel doctor`.

## 0.6.0

- `kestrel website report`, with `--opportunities`.
- `kestrel sync` downloads Search Console data for the website in kestrel.yaml (not with `--app`).
- `kestrel keywords research` on Google adds the website's Search Console queries and figures.

## 0.5.0

- `kestrel campaign link`, `list`, `delete` and `report`.

## 0.4.0

- `kestrel sync`, `kestrel report` and `kestrel auth admob`.

## 0.3.0

- `kestrel keywords track`, safe for cron.
- `kestrel metadata record`, `list`, `delete` and `compare`.

## 0.2.0

- `kestrel keywords research` and `kestrel keywords relevance`.

## 0.1.0

- `kestrel init` and `kestrel doctor`.
