#!/usr/bin/env bash
# Installs single-node VictoriaMetrics and vmagent, each with its own system
# user and data directory. Neither service is enabled: lessons start them.
set -euo pipefail

tmp=$(mktemp -d) && cd "$tmp"
trap '[[ $? -eq 0 && ${DEBUG:-} != true ]] && rm -rf "$tmp"' EXIT

version="${VICTORIAMETRICS_VERSION?}"
arch="${TARGETARCH:-amd64}"
release="https://github.com/VictoriaMetrics/VictoriaMetrics/releases/download/${version}"

for archive in "victoria-metrics-linux-${arch}-${version}" "vmutils-linux-${arch}-${version}"; do
    curl -fsSL --remote-name-all "${release}/${archive}"{.tar.gz,_checksums.txt}
    tar xzf "${archive}.tar.gz"
    sha256sum --ignore-missing --check "${archive}_checksums.txt"
done

install -m 755 victoria-metrics-prod /usr/local/bin/victoria-metrics
install -m 755 vmagent-prod /usr/local/bin/vmagent

for user in victoriametrics vmagent; do
    adduser --system --group --disabled-login --disabled-password --home "/var/lib/${user}" "$user"
    mkdir -p "/var/lib/${user}"
    chown "${user}:${user}" "/var/lib/${user}"
done
