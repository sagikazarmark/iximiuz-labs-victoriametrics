# Iximiuz Labs content

## Quickstart

0. [Install Docker](https://docs.docker.com/get-docker/)
0. Install and authenticate with [labctl](https://github.com/iximiuz/labctl).
0. Install [Dagger](https://docs.dagger.io/getting-started/installation).
0. Copy `.env.example` to `.env` (ie `cp .env.example .env`)
0. Edit `.env` to make sure all settings are correct

## Run

To push the content to the dev environment:

```bash
dagger call playground --name victoriametrics push --channel dev
```

To push the content to the live environment:

```bash
dagger call playground --name victoriametrics release
```
