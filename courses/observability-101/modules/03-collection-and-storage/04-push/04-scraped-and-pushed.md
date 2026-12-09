---
kind: unit

title: Scraped and Pushed

name: scraped-and-pushed
---

A scraped sample and a pushed sample enter vmagent through different doors.

Read the latte series from storage. Compare its labels with the beans the stocktake pushed in the last unit:

```bash
curl -sG http://localhost:8428/api/v1/export \
  --data-urlencode 'match[]=cafe_coffees_sold_total{drink="latte",instance="localhost:8080"}' \
  --data-urlencode 'start=-20s' | jq
```

::details-box
---
:summary: Example export response
---

```json
{
  "metric": {
    "__name__": "cafe_coffees_sold_total",
    "job": "cafe",
    "instance": "localhost:8080",
    "drink": "latte"
  },
  "values": [
    5,
    5
  ],
  "timestamps": [
    1791293306034,
    1791293316034
  ]
}
```
::

The scraped series has `job="cafe"` and `instance="localhost:8080"`; the pushed beans series has neither.
Both responses have the familiar shape: a series identity, values, timestamps.
The labels reflect how these samples arrived; the stored sample format has no separate field for scraped versus pushed.

### The life of a sample

Inside vmagent, both go through the same stages. In order:

1. **Parse.** The text line becomes a metric name, a label set, and a value. A scrape parses a whole response; a push parses the POST body.
2. **Stamp the time.** If the line had no timestamp, it gets the current one: scrape time for a scrape, arrival time for a push.
3. **Add the collector's labels.** Scraped samples get the target's `job` and `instance`. Pushed samples get nothing here; there is no target.
4. **Apply policy.** Rules that rewrite labels, drop samples, or cap how many series a target may produce. This lab has none, so every sample passes unchanged.
5. **Queue and send.** The sample joins a block bound for the remote-write URL.

::image-box
---
:src: __static__/life-of-a-sample.svg?v={{ now | unixEpoch }}
:alt: 'Scraped and pushed samples enter vmagent and pass through parse, stamp, label, policy, and send on their way to VictoriaMetrics'
---

Two doors in, one way out. Only scraped samples get job and instance
::

From step 4 on, a scraped sample and a pushed sample are handled exactly the same way. That's the point of having one collection layer:
producers can arrive by whatever path suits them, and storage sees one stream.

The pipeline reliability module will add rules at step 4 to rewrite labels, drop unwanted samples, and limit cardinality.

As with scraping, vmagent doesn't enforce the declared metric type.
