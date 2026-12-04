#!/usr/bin/env bash
set -euo pipefail

tmp=$(mktemp -d) && cd "$tmp"
trap '[[ $? -eq 0 && ${DEBUG:-} != true ]] && rm -rf "$tmp"' EXIT

if [[ -z ${VICTORIAMETRICS_VERSION:-} ]]; then
    VICTORIAMETRICS_VERSION=$(curl -s https://api.github.com/repos/VictoriaMetrics/VictoriaMetrics/releases/latest | jq -r .tag_name)
fi

curl -fsSL --remote-name-all "https://github.com/VictoriaMetrics/VictoriaMetrics/releases/download/${VICTORIAMETRICS_VERSION?}/victoria-metrics-linux-amd64-${VICTORIAMETRICS_VERSION?}{.tar.gz,_checksums.txt}"

sha256sum --ignore-missing --check "victoria-metrics-linux-amd64-${VICTORIAMETRICS_VERSION?}_checksums.txt"

tar xzf "victoria-metrics-linux-amd64-${VICTORIAMETRICS_VERSION?}.tar.gz"
install -m 755 victoria-metrics-prod /usr/local/bin/victoria-metrics

mkdir -p /var/lib/victoriametrics

adduser --system --group --disabled-login --disabled-password --home /var/lib/victoriametrics victoriametrics
chown victoriametrics:victoriametrics /var/lib/victoriametrics
