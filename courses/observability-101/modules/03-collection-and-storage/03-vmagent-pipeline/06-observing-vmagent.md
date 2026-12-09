---
kind: unit

title: Observing vmagent

name: observing-vmagent
---

vmagent produces two different kinds of metrics, and confusing them costs time during an incident.

**Per-target metrics** describe each scrape and travel with the target's samples to storage.
You met them in the scraping lesson, when VictoriaMetrics generated them; since you moved the job, vmagent does: `up`, `scrape_duration_seconds`, `scrape_samples_scraped`. They carry `job` and `instance`, and you read them by exporting from VictoriaMetrics:

```bash
curl -sG http://localhost:8428/api/v1/export \
  --data-urlencode 'match[]=scrape_duration_seconds{instance="localhost:8090"}' \
  --data-urlencode 'start=-30s'
```

```json
{"metric":{"__name__":"scrape_duration_seconds","job":"cafe","instance":"localhost:8090"},"values":[0.002,0.001,0.002],"timestamps":[1789944868685,1789944878685,1789944888685]}
```

**Process metrics** describe vmagent itself: how many targets it has, how many scrapes it has made, how its output queue is doing.
vmagent is an application too, so it serves them the way the cafe does, on its own `/metrics`:

```bash
curl -s http://localhost:8429/metrics | grep -E '^(vm_promscrape_targets\{type="static_configs"|vm_promscrape_scrapes_total|vmagent_remotewrite_(pending_data_bytes|retries_count_total|errors_total))'
```

```text
vm_promscrape_scrapes_total{status_code="200"} 154
vm_promscrape_targets{type="static_configs", status="down"} 0
vm_promscrape_targets{type="static_configs", status="up"} 2
vmagent_remotewrite_errors_total{url="1:secret-url"} 0
vmagent_remotewrite_pending_data_bytes{path="/var/lib/vmagent/persistent-queue/1_FF9C8EEDCB08798A", url="1:secret-url"} 0
vmagent_remotewrite_retries_count_total{url="1:secret-url"} 0
```

(Your counts will differ. After the outage in the previous unit, `errors_total` and `retries_count_total` won't be zero either: they're counters, so they keep the outage on record.
What matters is whether they're still climbing. Run the command again in a minute; if they haven't moved, the output side is healthy.)

Two targets up, none down, 154 successful scrapes, nothing pending, no errors or retries. That's a healthy collector in six lines, and none of them are in storage unless someone scrapes vmagent too.

::remark-box
Which is exactly what you'd do in production: add `localhost:8429` as a target of its own, so vmagent's process metrics land in storage next to everything else
and can be graphed and alerted on. The collector collecting itself is normal, not a trick. The same goes for VictoriaMetrics, which serves its own `/metrics` on `localhost:8428`.
::

### The inspection sequence

Put the surfaces together and you have a repeatable way to check a collection pipeline, top to bottom:

| Step | Where | Question it answers |
|---|---|---|
| 1. Read the config | `/etc/vmagent/vmagent.yml` | What should be collected? |
| 2. Check the targets | `:8429/api/v1/targets` | Is each target reachable, and what did it return? |
| 3. Check the process | `:8429/metrics` | Is the collector keeping up, and is its output flowing? |
| 4. Check storage | `:8428/api/v1/export` | Did the samples actually arrive? |

Each step trusts the one before it. A missing series in step 4 is a config problem, a target problem, or a forwarding problem,
and steps 1 to 3 tell you which.
