#!/usr/bin/env bash
# Waits until every URL given answers with a 2xx, or gives up after a minute.
#
# Usage: wait.sh <url>...
set -euo pipefail

for url in "$@"; do
    deadline=$((SECONDS + 60))
    until curl -fs --max-time 2 -o /dev/null "$url"; do
        if (( SECONDS >= deadline )); then
            echo "Timed out waiting for $url" >&2
            exit 1
        fi
        sleep 1
    done
done
