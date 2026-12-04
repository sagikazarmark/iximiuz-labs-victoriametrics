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

describe "Samples stage is available"
run curl -sf http://127.0.0.1:8080/samples

describe "Metrics endpoint exposes cafe metrics"
run bash -c "curl -sf http://127.0.0.1:8080/metrics | grep -q cafe_inside_temperature_celsius"

describe "Web assets were processed by Dioxus"
run bash -c "! curl -sf http://127.0.0.1:8080/ | grep -q 'This should be replaced by dx'"

describe "jq is installed"
run command -v jq

describe "VictoriaMetrics is installed and executable"
run test -x /usr/local/bin/victoria-metrics

describe "vmagent is installed and executable"
run test -x /usr/local/bin/vmagent

describe "The collection pipeline is installed but not enabled"
run bash -c "! systemctl is-enabled --quiet victoriametrics && ! systemctl is-enabled --quiet vmagent"

describe "Both scrapers have an empty scrape file to start from"
run test -f /etc/victoriametrics/scrape.yml -a -f /etc/vmagent/vmagent.yml

describe "The second-cafe unit template is installed"
run test -f /etc/systemd/system/observable-cafe@.service

describe "cafe-stocktake is installed and executable"
run test -x /usr/local/bin/cafe-stocktake

# cafe-stocktake against a test shelf, with a stand-in curl that saves the
# POST body instead of sending it.
stocktake_dir=$(mktemp -d)
printf 'light 3800\ndark 2200\n' > "$stocktake_dir/shelf"
cat > "$stocktake_dir/curl" <<'EOF'
#!/usr/bin/env bash
while (( $# )); do
    [[ $1 == --data-binary ]] && printf '%s' "$2" > "$(dirname "$0")/body"
    shift
done
EOF
chmod +x "$stocktake_dir/curl"

stocktake() {
    PATH="$stocktake_dir:$PATH" CAFE_SHELF="$stocktake_dir/shelf" \
        VMAGENT_URL=http://localhost:8429 /usr/local/bin/cafe-stocktake "$@"
}

beans=$'cafe_stocktake_beans_grams{roast="light"} 3800\ncafe_stocktake_beans_grams{roast="dark"} 2200'

stocktake_without_heartbeat() {
    local out
    out=$(stocktake) || return 1
    [[ $out == "Counted the shelf:"$'\n'"$beans"$'\n\n'"Sending to http://localhost:8429/api/v1/import/prometheus"$'\n'"Done." ]] &&
        [[ $(cat "$stocktake_dir/body") == "$beans" ]]
}

stocktake_with_heartbeat() {
    local out body now beat
    now=$(date +%s)
    out=$(stocktake --heartbeat) || return 1
    body=$(cat "$stocktake_dir/body")
    [[ $body =~ ^"$beans"$'\n'cafe_stocktake_last_success_timestamp_seconds\ ([0-9]+)$ ]] || return 1
    beat=${BASH_REMATCH[1]}
    (( beat >= now && beat <= now + 5 )) &&
        [[ $out == "Counted the shelf:"$'\n'"$body"$'\n\n'* ]]
}

describe "cafe-stocktake prints and posts only the bean lines"
run stocktake_without_heartbeat

describe "cafe-stocktake --heartbeat adds the last-success timestamp"
run stocktake_with_heartbeat

describe "cafe-stocktake rejects unknown arguments"
run bash -c "! PATH='$stocktake_dir:$PATH' CAFE_SHELF='$stocktake_dir/shelf' /usr/local/bin/cafe-stocktake --heartbeats"

rm -rf "$stocktake_dir"

describe "Cafe helper scripts are installed and executable"
run test -x /usr/share/observable-cafe/api.sh -a -x /usr/share/observable-cafe/open.sh -a -x /usr/share/observable-cafe/wait.sh

describe "Caddy is installed and executable"
run test -x /usr/bin/caddy

wait_for "Caddy service is running" 60 systemctl is-active caddy

describe "Cafe Admin port redirects to /admin"
run bash -c "curl -s -o /dev/null -w '%{redirect_url}' http://127.0.0.1:8081/ | grep -q '/admin$'"

describe "Cafe Admin port proxies the cafe"
run curl -sfL http://127.0.0.1:8081/

exit $exitCode
