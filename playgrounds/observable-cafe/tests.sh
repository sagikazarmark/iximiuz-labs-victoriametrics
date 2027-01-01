#!/usr/bin/env bash
set -uo pipefail

exitCode=0

describe() { echo -ne "\033[0;34m$1...\033[0m"; }
success()  { echo -e "\033[0;32mPASS\033[0m"; }
fail()     { echo -e "\033[0;31mFAIL\033[0m"; exitCode=1; }
run()      { "$@" > /dev/null 2>&1 && success || fail; }

wait_for() {
    local description="$1"
    local timeout="$2"
    shift 2

    describe "$description"

    local deadline=$((SECONDS + timeout))
    until "$@" > /dev/null 2>&1; do
        if (( SECONDS >= deadline )); then
            fail
            return 1
        fi

        sleep 2
    done

    success
}

describe "Observable Cafe is installed and executable"
run test -x /usr/local/bin/observable-cafe

describe "Observable Cafe web bundle is installed"
run test -f /usr/local/lib/observable-cafe/public/index.html

wait_for "Observable Cafe service is running" 60 systemctl is-active observable-cafe

wait_for "Observable Cafe index is ready" 60 curl -sf http://127.0.0.1:8080/

check_history() {
    observable-cafe generate --preset types --seed 42 \
        --start 2026-12-30T08:00:00Z --duration 10h --scrape-interval 10s |
        grep -Fx 'cafe_coffees_sold_total{drink="latte"} 59 1798626600000'
}

describe "Observable Cafe generates timestamped sales history"
run check_history

describe "Metrics endpoint exposes cafe metrics"
run bash -c "curl -sf http://127.0.0.1:8080/metrics | grep -q cafe_inside_temperature_celsius"

describe "Web assets were processed by Dioxus"
run bash -c "! curl -sf http://127.0.0.1:8080/ | grep -q 'This should be replaced by dx'"

describe "Caddy is installed and executable"
run test -x /usr/bin/caddy

wait_for "Caddy service is running" 60 systemctl is-active caddy

describe "Cafe Admin port redirects to /admin"
run bash -c "curl -s -o /dev/null -w '%{redirect_url}' http://127.0.0.1:8081/ | grep -q '/admin$'"

describe "Cafe Admin port proxies the cafe"
run curl -sfL http://127.0.0.1:8081/

exit $exitCode
