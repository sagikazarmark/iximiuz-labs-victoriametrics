---
kind: unit

title: Scrape Interval

name: scrape-interval
---

Look at the timestamps in the temperature export again:

```text
1791502286034, 1791502296034, 1791502306034, 1791502316034, ...
```

Ten thousand milliseconds apart, every time. That's the **scrape interval**: how long the collector waits between two scrapes of the same target.
Module 2 mentioned it once, as the monitoring-system name for how often a sample is taken.

It's the `scrape_interval: 10s` you wrote under `global`.
A second setting comes with it: the **scrape timeout**, how long one scrape may take before the collector gives up and counts it as failed.
It defaults to ten seconds, and it can't be longer than the interval.

| Setting | In the lab | Meaning |
|---|---|---|
| **Scrape interval** | `10s` | Time between two scrapes of this target |
| **Scrape timeout** | `10s` (default) | How long one scrape may take before the collector gives up and counts it as failed |

::remark-box
Ten seconds is a lab setting so you don't sit around waiting.
Fifteen to sixty seconds is the usual range in production, and the rest of this unit is why.
::

### What the cadence can't see

Now look at the Central cafe's values in that same export: `20, 22, 23, 21, 22, 23`.

The cafe's thermometer moves every five to ten seconds. The collector looks every ten.
Whatever the thermometer did between two looks is gone, exactly as it was gone between two notebook entries in the metric types lesson.
A spike that rises and falls inside one interval leaves no sample.

The counter doesn't have this problem, and the scrape cycle showed why: ten sales between two scrapes still add up to ten in the next sample.
A gauge reports what is; a counter reports what has been. The cadence hurts the first much more than the second.

And the configured spacing is a plan, not a promise.
The collector stamps each sample with its scheduled time, so a scrape that runs a little late doesn't shift the timestamp.
A scrape that runs into its timeout, though, is a failed scrape with no sample at all, and it leaves a gap.
Ten seconds is the intent. The stored timestamps are the truth.

### What it costs

Turn the interval around and you get the **sampling frequency**: how many samples each series gets per unit of time. It's what Module 2 called the resolution of your data.

Every one of those samples is kept, for every series, for as long as the database's **retention period** says.
VictoriaMetrics keeps samples for one month unless told otherwise. Three numbers decide how much that adds up to:

```text
samples per day  ≈ series × samples per series per day
retained samples ≈ samples per day × retention period
```

The series count is cardinality, from the labels lesson, counted across every instance.
For a setup with 1,000 series and 30 days of retention:

| Scrape interval | Samples per series per day | Samples per day | Retained samples over 30 days |
|---:|---:|---:|---:|
| 15 s | 5,760 (4 per minute) | 5,760,000 | **172,800,000** |
| 60 s | 1,440 (1 per minute) | 1,440,000 | **43,200,000** |

Four times the frequency, four times the samples. Doubling the series doubles it again, and so does doubling retention.
The three multiply, which makes the interval a trade-off, not a free setting:

- Shorter interval: smaller gaps, more samples to store. Still gaps.
- Longer interval: fewer samples, cheaper, bigger gaps.

That's a count of samples, not bytes.
On paper, a sample is sixteen bytes: an eight-byte timestamp and an eight-byte value.
Time series databases store far less, because the samples are so predictable: timestamps ten seconds apart, a temperature that reads `22` after `22`, a counter climbing in small steps.
The database keeps the differences rather than the full numbers, and the differences are tiny.
Prometheus documents an average of one to two bytes per sample; VictoriaMetrics typically does better.
How much better depends on the data, so the table stops at samples, and the bytes are something you measure on the running database.
