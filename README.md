# Iximiuz Labs content

VictoriaMetrics content for [iximiuz Labs](https://labs.iximiuz.com): playgrounds, tutorials, courses and the vendor page,
built with [niximiuz](https://github.com/sagikazarmark/niximiuz).

## Quickstart

1. Install [Nix](https://nixos.org/download/) and [devenv](https://devenv.sh/getting-started/).
1. Install [Docker](https://docs.docker.com/get-docker/) (with buildx).
1. Enter the shell: `devenv shell`. It provides `niximiuz`, `labctl`, `just`, `jq` and `yq`.
1. Authenticate with iximiuz Labs: `labctl auth login`.

Run `niximiuz --help` for the commands that push and test content, and `just` for the recipes that build it.

## Environments

Every entry is built for one environment at a time:

| Environment | Name | Who pushes it |
| --- | --- | --- |
| `live` | `victoriametrics` | CI, after approval in the _Deploy_ workflow |
| `staging` | `victoriametrics-staging` | CI, on every merge to `main` |
| preview `pr-<n>` | `victoriametrics-pr-6` | CI, for every pull request that changes the entry |
| workspace, e.g. `mark` | `victoriametrics-mark` | you, from your machine |

Use the published **live** name for links and playground references in every environment. For example, the tutorial
in `tutorials/getting-started-kubernetes` is `victoriametrics-getting-started-kubernetes` on the platform.
Only the entry being built gets the environment's name suffix, title prefix and access settings.

## Work on content

Push to your own workspace (private to you):

```bash
export NIXIMIUZ_ENV=mark                           # or --env mark on each command

niximiuz push playground victoriametrics --create  # --create: the first time
niximiuz show playground victoriametrics           # its name and page URL
niximiuz remove playground victoriametrics         # from the workspace
```

Build without pushing:

```bash
just build tutorial getting-started-kubernetes   # content, for staging by default
niximiuz check playground victoriametrics        # content and images
niximiuz changed main HEAD                       # what a branch changes
nix flake check                                  # every entry
```

## Test

`niximiuz test <kind> <name> [--env <env>] [--tier free]` starts content as an environment has it and checks it:

- playgrounds run `tests/run.sh` (with the session ID) or `tests.sh` (on the first terminal tab's machine)
- tutorials run `solution/run.sh`, then wait for their tasks
- courses do the same for every lesson with a playground, after enrolling you; `observability-101/02-metrics-data-model`
  names one module's lessons, `.../01-metric-samples` one lesson

Without tests or a solver, it checks that the session starts. `niximiuz tests` lists every test.

## CI

The workflows call [niximiuz's shared workflows](https://github.com/sagikazarmark/niximiuz#github-workflows), pinned to
the niximiuz commit `flake.lock` holds: update both together.

- _Pull request_ pushes a preview of every changed entry, tests them, and comments the links. Closing the pull request
  removes them.
- _Release_ starts a _Deploy_ run for every entry a push to `main` changes.
- _Deploy_ pushes to staging and tests it, waits for approval on the `live` environment, then pushes to live and tests
  it again.
- _Test_ tests staging, live or a preview (`pr-<n>`) by hand.

Tests run on the premium and free tiers, one session at a time.

## Templates

Pages (`index.md`, a playground's `README.md`, course pages) are templates rendered by niximiuz:

- `@data.bake.<var>@`: a shared value from `vars.nix`, overridden by values the matching Bake module publishes
  in `passthru.vars`. Modules import their own defaults explicitly (see `playgrounds/observable-cafe/bake.nix`).
- `{% readFileBlock "solution/solve.sh" "install" %}`, `{% include "partial" %}`.

See the [niximiuz README](https://github.com/sagikazarmark/niximiuz#templates) for the full syntax.
