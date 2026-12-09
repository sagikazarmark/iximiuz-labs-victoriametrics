---
kind: unit

title: Reading Stored Samples

name: reading-stored-samples
---

The notebook used to show you each observation. What does a sample look like inside VictoriaMetrics?

Give the collector half a minute or so for a few scrapes.
VictoriaMetrics' **export** API hands back collected samples. Ask for the cafe's latte series over the last minute:

```bash
curl -sG http://localhost:8428/api/v1/export \
  --data-urlencode 'match[]=cafe_coffees_sold_total{drink="latte"}' \
  --data-urlencode 'start=-1m' | jq
```

`match[]` takes a **series selector**: here, the metric name and `drink="latte"` select the latte count.
`start=-1m` asks for the last minute. You'll use selectors throughout the querying module;
for now, this one names the series we want to inspect.

```json
{
  "metric": {
    "__name__": "cafe_coffees_sold_total",
    "job": "cafe",
    "instance": "localhost:8080",
    "drink": "latte"
  },
  "values": [
    2,
    2,
    2
  ],
  "timestamps": [
    1791502246034,
    1791502256034,
    1791502266034
  ]
}
```

The answer has one JSON object per series:

- `metric` is the series identity: its complete label set.
- `values` and `timestamps` are two arrays of the same length, in time order. Sample *n* is `values[n]` at `timestamps[n]`.
- The timestamps are Unix milliseconds, ten seconds apart. That's the scrape time from the last lesson, stamped by the collector.

::image-box
---
:src: __static__/export-to-samples.svg?v={{ now | unixEpoch }}
:alt: 'The export object for the latte series next to the same series as a time-series card: metric becomes the identity, and the first value and the first timestamp together become the first sample, 23:30:46 UTC with the value 2'
---

One export object is one series: its identity, and its samples in two parallel arrays
::

Three samples, all with the value `2`. Those are the two lattes already sold when the lesson started.
If you haven't sold more, each scrape records the same count at a new time.
Your timestamps and number of samples will depend on when you run the command.

Two labels in `metric` never appeared on the cafe's endpoint:
`job` is the name you gave the job, and `instance` is the address you listed.
The collector put them there. You'll see why once there's a second cafe.

::details-box
---
:summary: Reading a timestamp as a date
---

Divide a Unix-millisecond timestamp by `1000` to get seconds, then let `jq` convert it:

```bash
curl -sG http://localhost:8428/api/v1/export \
  --data-urlencode 'match[]=cafe_coffees_sold_total{drink="latte"}' \
  --data-urlencode 'start=-1m' | jq -r '.timestamps[0] / 1000 | todate'
```

For the first timestamp in the example:

```text
2026-10-08T23:30:46Z
```
::

::details-box
---
:summary: Export request parameters
---

| Parameter | What it takes | Example |
|---|---|---|
| `match[]` | A series selector: a metric name, optionally followed by labels to narrow it down | `cafe_inside_temperature_celsius`, `cafe_coffees_sold_total{drink="latte"}` |
| `start`, `end` | The time window, as a date (`2026-10-06T13:10:00Z`), a Unix timestamp, or relative to now (`-1m`) | `start=-1m` |

`--data-urlencode` encodes the brackets and braces for the URL.
::

### Where the type went

Nothing in that output says `cafe_coffees_sold_total` is a counter.
A stored sample is an identity, a value, and a time. The type isn't part of it.
It still lives where the metric types lesson put it: in the definition, and in your interpretation.

::details-box
---
:summary: What happens to HELP and TYPE?
---

VictoriaMetrics does keep the latest `# TYPE` and `# HELP` lines in memory, on the side,
for people and tools that want to read about a metric.
It doesn't check the samples against this metadata, and the metadata doesn't survive a restart.
::

Export answers "did the sample get here, and what does it say?"
Calculations such as "how many per second?" belong to the query API, which you'll use in the next module.
