#!/usr/bin/env bash
set -uo pipefail

exitCode=0

describe() { echo -ne "\033[0;34m$1...\033[0m"; }
success()  { echo -e "\033[0;32mPASS\033[0m"; }
fail()     { echo -e "\033[0;31mFAIL\033[0m"; exitCode=1; }
run()      { "$@" > /dev/null 2>&1 && success || fail; }

describe "VictoriaMetrics is installed and executable"
run victoria-metrics --version

describe "VictoriaMetrics service is running"
run systemctl is-active victoriametrics

describe "VictoriaMetrics is healthy"
run curl -sf http://127.0.0.1:8428/health

describe "Caddy proxy is healthy"
run curl -sf http://127.0.0.1:18428/health

describe "Can write a metric"
run curl -sf -d 'test_metric{job="test"} 1' http://127.0.0.1:8428/api/v1/import/prometheus

describe "Can query metrics"
run curl -sf 'http://127.0.0.1:8428/api/v1/query?query=up'

exit $exitCode
