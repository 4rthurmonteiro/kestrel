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

kestrel metadata record my-app --note "New subtitle" --store app-store --date 2026-12-01
kestrel metadata list
kestrel metadata compare 1 --window 14
```

`keywords track` is meant for a daily cron job: it never prompts, is safe to
run twice in a day, and refuses to overlap with another run.

`keywords research` options: `--channel app-store,google-play,google`,
`--limit` (keywords per country and channel, default 20), `--alphabet`
(expand each seed with a to z, slower), `--format terminal|html|csv|json`,
`--output <file>`, `--quiet`. Responses are cached for a day in
`~/.kestrel/cache/`, so a second run is fast.

Global options: `--config <path>` (default `kestrel.yaml`), `--version`.
Set `KESTREL_HOME` to use a folder other than `~/.kestrel`.

From the repository:

```sh
dart run packages/kestrel_cli/bin/kestrel.dart doctor
```
