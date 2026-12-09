# Iximiuz Labs content

VictoriaMetrics content for [iximiuz Labs](https://labs.iximiuz.com): playgrounds, tutorials, courses and the vendor page,
built with [niximiuz](https://github.com/sagikazarmark/niximiuz).

## Quickstart

1. Install [Nix](https://nixos.org/download/) and [devenv](https://devenv.sh/getting-started/).
1. Install [Docker](https://docs.docker.com/get-docker/) (with buildx).
1. Enter the shell: `devenv shell`. It provides `labctl`, `just`, `jq` and `yq`.
1. Authenticate with iximiuz Labs: `labctl auth login`.

Run `just` to list the recipes.

## Environments

Every entry is built for one environment at a time:

| Environment | Name | Who publishes it |
| --- | --- | --- |
| `live` | `victoriametrics` | CI, after approval in the _Release content_ workflow |
| `staging` | `victoriametrics-staging` | CI, on every merge to `main` |
| preview `pr-<n>` | `victoriametrics-pr-6` | CI, for every pull request that changes the entry |
| workspace, e.g. `mark` | `victoriametrics-mark` | you, from your machine |

Links between entries (`lib.nameOf` in manifests, `{% nameOf "playground" "victoriametrics" %}` in pages) resolve to the
same environment. Previews and workspaces only hold the entries they include (in CI: the ones the pull request
changes); links to anything else go to live.

## Work on content

Publish to your own workspace (private to you):

```bash
export NIXIMIUZ_ENV=mark

just publish playground victoriametrics
just url playground victoriametrics
```

Build without publishing:

```bash
just build tutorial getting-started-kubernetes   # content, for staging by default
just check playground victoriametrics            # content and images
nix flake check                                  # every entry
```

Remove an entry from your workspace with `just unpreview <kind> <name> mark`.

## Templates

Pages (`index.md`, a playground's `README.md`, course pages) are templates rendered by niximiuz:

- `@data.bake.<var>@`: a value from `vars.nix`, overridden by the entry's own `vars.nix`.
- `{% readFileBlock "solution/solve.sh" "install" %}`, `{% include "partial" %}`, `{% nameOf "kind" "entry" %}`.

See the [niximiuz README](https://github.com/sagikazarmark/niximiuz#templates) for the full syntax.
