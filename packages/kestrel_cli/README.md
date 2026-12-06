# kestrel_cli

The `kestrel` command line interface.

```sh
kestrel init      # create kestrel.yaml and ~/.kestrel/credentials.yaml
kestrel doctor    # check config, credentials, storage and connectivity

kestrel keywords research "card game" --country br,us
kestrel keywords research --app my-app --format html -o report.html
kestrel keywords relevance set my-app irrelevant "card game free"
kestrel keywords relevance list my-app
```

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
