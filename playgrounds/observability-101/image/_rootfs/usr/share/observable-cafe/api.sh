#!/usr/bin/env bash
# Calls one of Observable Cafe's server functions, the way the cafe page does.
#
# Usage: api.sh <port> <function> [json-body]
#
#   api.sh 8080 snapshot '{"observe_every":7}'   # open the cafe: starts its clock
#   api.sh 8080 buy '{"drink":2}'                # sell a latte
#
# Menu order: 0 espresso, 1 cappuccino, 2 latte, 3 americano.
set -euo pipefail

port="$1"
fn="$2"
body="${3:-}"
[[ -n "$body" ]] || body="{}"
bin="${CAFE_BIN:-/usr/local/lib/observable-cafe/observable-cafe}"

# Server-function paths carry a per-build hash; read it off the installed binary.
path=$(grep -a -o "/api/${fn}[0-9][0-9]*" "$bin" | head -n 1)
if [[ -z "$path" ]]; then
    echo "No server function called '$fn' in $bin" >&2
    exit 1
fi

curl -fsS --max-time 3 -X POST -H 'Content-Type: application/json' --data "$body" "http://127.0.0.1:${port}${path}" > /dev/null
