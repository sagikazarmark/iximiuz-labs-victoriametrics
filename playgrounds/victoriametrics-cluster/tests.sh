#!/usr/bin/env bash
set -uo pipefail

exitCode=0

describe() { echo -ne "\033[0;34m$1...\033[0m"; }
success()  { echo -e "\033[0;32mPASS\033[0m"; }
fail()     { echo -e "\033[0;31mFAIL\033[0m"; exitCode=1; }
run()      { "$@" > /dev/null 2>&1 && success || fail; }

describe "vmstorage is healthy on storage-01"
run curl -sf http://storage-01:8482/health

describe "vmstorage is healthy on storage-02"
run curl -sf http://storage-02:8482/health

describe "vminsert is healthy"
run curl -sf http://gateway:8480/health

describe "vmselect is healthy"
run curl -sf http://gateway:8481/health

describe "vmagent is healthy"
run curl -sf http://gateway:8429/health

describe "Caddy proxy is healthy"
run curl -sf http://gateway:18481/health

describe "Can write a metric through vminsert"
run curl -sf -d 'test_metric{job="test"} 1' http://gateway:8480/insert/0/prometheus/api/v1/import/prometheus

describe "Can query metrics through vmselect"
run curl -sf 'http://gateway:8481/select/0/prometheus/api/v1/query?query=up'

describe "Scrape config exists"
run ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null gateway "cat /etc/vmagent/scrape.yaml"

exit $exitCode
