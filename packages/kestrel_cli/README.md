# kestrel_cli

The `kestrel` command line interface.

```sh
kestrel init      # create kestrel.yaml and ~/.kestrel/credentials.yaml
kestrel doctor    # check config, credentials, storage and connectivity
```

Global options: `--config <path>` (default `kestrel.yaml`), `--version`.
Set `KESTREL_HOME` to use a folder other than `~/.kestrel`.

From the repository:

```sh
dart run packages/kestrel_cli/bin/kestrel.dart doctor
```
