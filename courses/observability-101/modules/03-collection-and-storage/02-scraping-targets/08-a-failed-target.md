---
kind: unit

title: A Failed Target

name: a-failed-target
---

Time to break something: the Riverside cafe.
It has no tab of its own (the :tab{text='Cafe' id='http-port-cafe'} tab is the Central cafe); it runs as a separate service, `observable-cafe@riverside`, on the same machine.
Stop it from the terminal:

```bash
sudo systemctl stop observable-cafe@riverside
```

Wait ten seconds, one scrape interval, then ask VictoriaMetrics about that target:

```bash
curl -s http://localhost:8428/api/v1/targets | jq '.data.activeTargets[] | select(.labels.instance == "localhost:8090") | {labels, scrapeUrl, health, lastScrape, lastScrapeDuration, lastSamplesScraped, lastError}'
```

```json
{
  "labels": {
    "instance": "localhost:8090",
    "job": "cafe"
  },
  "scrapeUrl": "http://localhost:8090/metrics",
  "health": "down",
  "lastScrape": "2026-10-12T03:30:01.222+02:00",
  "lastScrapeDuration": 0.002,
  "lastSamplesScraped": 0,
  "lastError": "cannot perform request to \"http://localhost:8090/metrics\": Get \"http://localhost:8090/metrics\": dial tcp4 127.0.0.1:8090: connect: connection refused; try -enableTCP6 command-line flag for dialing ipv6 addresses"
}
```

Everything you need is in those fields, in the order you'd read them during an incident:

1. **`health`** went from `up` to `down`. Something is wrong with collection from this target.
2. **`lastScrape`** says when the collector last tried. It's still trying, every ten seconds.
3. **`lastSamplesScraped`** is `0`. No samples came back at all.
4. **`lastError`** says why: `connection refused`. Nothing is listening on port 8090.

That last line is the difference between a metric and a diagnosis.
`up=0` tells you a scrape failed; the error tells you it failed because nothing answered the connection, which is a different fix from a timeout or a `500`.

### The stored evidence

Now the metric. Read `up` for Riverside over the last few minutes:

```bash
curl -sG http://localhost:8428/api/v1/export \
  --data-urlencode 'match[]=up{instance="localhost:8090"}' \
  --data-urlencode 'start=-5m' | jq
```

```json
{
  "metric": {
    "__name__": "up",
    "job": "cafe",
    "instance": "localhost:8090"
  },
  "values": [
    1,
    1,
    1,
    1,
    1,
    1,
    1,
    1,
    1,
    0,
    0
  ],
  "timestamps": [
    1791768501223,
    1791768511223,
    1791768521223,
    1791768531223,
    1791768541223,
    1791768551223,
    1791768561223,
    1791768571223,
    1791768581223,
    1791768591223,
    1791768601223
  ]
}
```

Successes, then zeros, still ten seconds apart. The collector kept its schedule; the target stopped answering.

::simple-task
---
:tasks: tasks
:name: verify_riverside_down
---
#active
Stop the Riverside cafe and wait for VictoriaMetrics to record `up=0` for it.

#completed
VictoriaMetrics has recorded a failed scrape of the Riverside cafe.
::

What about the cafe's own series? Read the Riverside temperature:

```bash
curl -sG http://localhost:8428/api/v1/export \
  --data-urlencode 'match[]=cafe_inside_temperature_celsius{instance="localhost:8090"}' \
  --data-urlencode 'start=-5m' | jq
```

```json
{
  "metric": {
    "__name__": "cafe_inside_temperature_celsius",
    "job": "cafe",
    "instance": "localhost:8090"
  },
  "values": [
    24,
    21,
    22,
    23,
    21,
    21,
    23,
    22,
    24,
    null
  ],
  "timestamps": [
    1791768501223,
    1791768511223,
    1791768521223,
    1791768531223,
    1791768541223,
    1791768551223,
    1791768561223,
    1791768571223,
    1791768581223,
    1791768591222
  ]
}
```

Readings up to the moment the cafe stopped, and then nothing. A failed scrape produces no samples for the target's series; only the per-scrape metrics, such as `up`, keep going.
The collector noticed on its own: `up` went to `0` on the first failed scrape, and `lastError` says why. Later in the course, an alert will watch exactly that.

::remark-box
The `null` at the end is a **staleness marker**: one last sample the collector writes when a series it was scraping goes missing, so storage knows the series stopped rather than merely paused.
It's a special value with no text spelling of its own, which is why export prints it as `null`.
::

::image-box
---
:src: __static__/failed-target.svg?v={{ now | unixEpoch }}
:alt: 'The Riverside cafe stops between two scrapes: the next two scrapes fail with connection refused and up records 0, the temperature series gets a null staleness marker and then nothing; after the restart up returns to 1'
---

The collector keeps its schedule; up records the failures, the cafe series goes stale
::

### Recovery

Start the Riverside cafe again:

```bash
sudo systemctl start observable-cafe@riverside
```

Ten seconds later, the target is back:

```bash
curl -s http://localhost:8428/api/v1/targets | jq '.data.activeTargets[] | select(.labels.instance == "localhost:8090") | {labels, health, lastScrape, lastError}'
```

```json
{
  "labels": {
    "instance": "localhost:8090",
    "job": "cafe"
  },
  "health": "up",
  "lastScrape": "2026-10-12T03:30:11.222+02:00",
  "lastError": ""
}
```

And the outage is now a permanent part of the record:

```bash
curl -sG http://localhost:8428/api/v1/export \
  --data-urlencode 'match[]=up{instance="localhost:8090"}' \
  --data-urlencode 'start=-5m' | jq
```

```json
{
  "metric": {
    "__name__": "up",
    "job": "cafe",
    "instance": "localhost:8090"
  },
  "values": [
    1,
    1,
    1,
    1,
    1,
    1,
    1,
    1,
    1,
    0,
    0,
    1
  ],
  "timestamps": [
    1791768501223,
    1791768511223,
    1791768521223,
    1791768531223,
    1791768541223,
    1791768551223,
    1791768561223,
    1791768571223,
    1791768581223,
    1791768591223,
    1791768601223,
    1791768611223
  ]
}
```

A run of zeros, one per failed scrape, exactly as long as the cafe was down, recorded with timestamps. Nobody had to be watching.

::simple-task
---
:tasks: tasks
:name: verify_riverside_up
---
#active
Start the Riverside cafe again and wait for VictoriaMetrics to record `up=1` for it.

#completed
VictoriaMetrics is scraping the Riverside cafe again.
::

Notice what you did not check: whether the Riverside cafe was selling coffee, whether its thermometer made sense, whether anything inside it worked.
You diagnosed **collection**, and only collection. That's what this evidence is for.
