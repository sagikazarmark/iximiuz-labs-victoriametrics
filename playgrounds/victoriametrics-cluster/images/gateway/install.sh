#!/usr/bin/env bash
set -euo pipefail

tmp=$(mktemp -d) && cd "$tmp"
trap '[[ $? -eq 0 && ${DEBUG:-} != true ]] && rm -rf "$tmp"' EXIT

if [[ -z ${VICTORIAMETRICS_VERSION:-} ]]; then
    VICTORIAMETRICS_VERSION=$(curl -s https://api.github.com/repos/VictoriaMetrics/VictoriaMetrics/releases/latest | jq -r .tag_name)
fi

curl -fsSL --remote-name-all "https://github.com/VictoriaMetrics/VictoriaMetrics/releases/download/${VICTORIAMETRICS_VERSION?}/victoria-metrics-linux-amd64-${VICTORIAMETRICS_VERSION?}-cluster{.tar.gz,_checksums.txt}"

sha256sum --ignore-missing --check "victoria-metrics-linux-amd64-${VICTORIAMETRICS_VERSION?}-cluster_checksums.txt"

tar xzf "victoria-metrics-linux-amd64-${VICTORIAMETRICS_VERSION?}-cluster.tar.gz"
install -m 755 vminsert-prod /usr/local/bin/vminsert
install -m 755 vmselect-prod /usr/local/bin/vmselect

curl -fsSL --remote-name-all "https://github.com/VictoriaMetrics/VictoriaMetrics/releases/download/${VICTORIAMETRICS_VERSION?}/vmutils-linux-amd64-${VICTORIAMETRICS_VERSION?}{.tar.gz,_checksums.txt}"

sha256sum --ignore-missing --check "vmutils-linux-amd64-${VICTORIAMETRICS_VERSION?}_checksums.txt"

tar xzf "vmutils-linux-amd64-${VICTORIAMETRICS_VERSION?}.tar.gz"
install -m 755 vmagent-prod /usr/local/bin/vmagent

mkdir -p /var/lib/vmagent

adduser --system --group --disabled-login --disabled-password --home /var/lib/vmagent victoriametrics
chown victoriametrics:victoriametrics /var/lib/vmagent
