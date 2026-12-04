#!/usr/bin/env bash
# Opens the cafe on the given port, the way a visitor's first page load does:
# waits for it to answer, then starts its clock. Scraping /metrics never does.
#
# Usage: open.sh <port>
set -euo pipefail

port="$1"
dir=$(dirname "$(readlink -f "$0")")

"$dir/wait.sh" "http://127.0.0.1:${port}/"
"$dir/api.sh" "$port" snapshot '{"observe_every":7}'
