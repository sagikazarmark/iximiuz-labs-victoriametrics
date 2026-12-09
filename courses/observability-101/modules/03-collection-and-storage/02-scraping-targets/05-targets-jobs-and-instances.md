---
kind: unit

title: Targets, Jobs, and Instances

name: targets-jobs-and-instances
---

Everything you've collected so far comes from one cafe.
Business is good, so let's say you open a second location.
With two cafes to keep track of, we'll give them names:
**Central** for your original shop and **Riverside** for the new one.

You'll want to collect the same metrics from both cafes and compare them.
Which cafe sells more coffee? To answer that, you'll need to keep track of which cafe each reading came from.

The playground already runs a second copy of the same application on port 8090.
Same metrics, separate counters, and nobody has bought anything there yet:

```bash
curl -s http://localhost:8090/metrics | grep -v '^#'
```

```text
cafe_inside_temperature_celsius 23
cafe_outside_temperature_celsius 13
```

Add it to the same job, next to the Central cafe. Open the file again:

```bash
sudoedit /etc/victoriametrics/scrape.yml
```

Add the Riverside cafe to the `targets` list:

```yaml [/etc/victoriametrics/scrape.yml]{9}
global:
  scrape_interval: 10s

scrape_configs:
  - job_name: cafe
    static_configs:
      - targets:
          - localhost:8080
          - localhost:8090
```

Then tell VictoriaMetrics to read it again:

```bash
curl -X POST http://localhost:8428/-/reload
```

::simple-task
---
:tasks: tasks
:name: verify_second_target
---
#active
Add the Riverside cafe to the `cafe` job and reload VictoriaMetrics.

#completed
VictoriaMetrics is scraping both cafes.
::

Every endpoint on that list is a **scrape target**. Give the Riverside cafe ten seconds for its first scrape, then ask VictoriaMetrics how each one is doing:

```bash
curl -s http://localhost:8428/api/v1/targets | jq '.data.activeTargets[] | {labels, scrapeUrl, health, lastScrape, lastScrapeDuration, lastSamplesScraped, lastError}'
```

```json
{
  "labels": {
    "instance": "localhost:8080",
    "job": "cafe"
  },
  "scrapeUrl": "http://localhost:8080/metrics",
  "health": "up",
  "lastScrape": "2026-10-09T01:32:16.033+02:00",
  "lastScrapeDuration": 0.001,
  "lastSamplesScraped": 4,
  "lastError": ""
}
{
  "labels": {
    "instance": "localhost:8090",
    "job": "cafe"
  },
  "scrapeUrl": "http://localhost:8090/metrics",
  "health": "up",
  "lastScrape": "2026-10-09T01:32:21.222+02:00",
  "lastScrapeDuration": 0.002,
  "lastSamplesScraped": 2,
  "lastError": ""
}
```

Two targets, one per line of the file's `targets` list.
The Riverside cafe returned two samples, its two thermometers; the Central cafe returned four, the thermometers plus a counter for each drink sold so far.

### A target is an address and a path

`scrapeUrl` is the whole target: scheme, address, and the **metrics path**.
The path is `/metrics` because nobody said otherwise. If a job's targets serve their metrics elsewhere, you set the path on the job in the collector's configuration; the application stays as it is:

```yaml
  - job_name: cafe
    metrics_path: /internal/metrics
    static_configs:
      - targets: [...]
```

### Instances and jobs

Each target is an **instance**: one process at one address.
Targets that do the same job are grouped into, well, a **job**. Both cafes serve coffee, so both belong to the job `cafe`.

Look at `labels` in the output. The collector turned the grouping into two labels:

- `job="cafe"`: which group the target belongs to
- `instance="localhost:8080"`: which target, exactly

The cafe never wrote those labels. It doesn't know it's called `cafe`, and it doesn't know its own address as seen from the collector.
**The collector adds them to every sample it scrapes from that target.**

| Term | What it is | In the lab | Where it comes from |
|---|---|---|---|
| **Target** | One endpoint the collector fetches | `http://localhost:8090/metrics` | An entry in `targets`, plus the default scheme and path |
| **Instance** | The label that names one target | `instance="localhost:8090"` | The target's address |
| **Job** | The label that names a group of targets doing the same work | `job="cafe"` | `job_name` |

### Collector labels join the identity

That has a consequence you can check. In the last module, a time series was identified by its metric name and its complete label set.
`job` and `instance` are part of that set now.

Read the inside temperature:

```bash
curl -sG http://localhost:8428/api/v1/export \
  --data-urlencode 'match[]=cafe_inside_temperature_celsius' \
  --data-urlencode 'start=-1m' | jq
```

```json
{
  "metric": {
    "__name__": "cafe_inside_temperature_celsius",
    "job": "cafe",
    "instance": "localhost:8090"
  },
  "values": [
    20,
    22,
    23,
    24
  ],
  "timestamps": [
    1791502301222,
    1791502311222,
    1791502321222,
    1791502331222
  ]
}
{
  "metric": {
    "__name__": "cafe_inside_temperature_celsius",
    "job": "cafe",
    "instance": "localhost:8080"
  },
  "values": [
    20,
    22,
    23,
    21,
    22,
    23
  ],
  "timestamps": [
    1791502286034,
    1791502296034,
    1791502306034,
    1791502316034,
    1791502326034,
    1791502336034
  ]
}
```

If Riverside shows fewer samples than Central, it joined the list less than a minute ago. Export again a little later and the counts even out.

One metric name on the endpoints, two series in storage. The label set tells them apart, and the label that does it is one the collector added.

::image-box
---
:src: __static__/collector-labels.svg?v={{ now | unixEpoch }}
:alt: 'The Central and Riverside cafes both serve cafe_inside_temperature_celsius; the collector adds job="cafe" and an instance label per cafe, so storage holds two series, each identified by __name__, job, and instance'
---

Labels added by the collector turn one metric name into two series
::

Look at `metric` once more. There's no separate field for the metric name:
`cafe_inside_temperature_celsius` is stored as the value of a label called `__name__`, next to `job` and `instance`.
To the database, **the metric name is one more label**. It's the same rule as in the labels lesson, "same name and same label set means same series," with the name folded into the set.

::remark-box
This is also the cardinality lesson, one level up.

Every series a target exposes becomes one stored series **per instance**.
Ten replicas (identical running copies) of a service with fifty series each is five hundred series, before anyone adds a label of their own.
::
