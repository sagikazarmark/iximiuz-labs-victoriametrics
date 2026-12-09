---
kind: unit

title: Exposition Format

name: exposition-format
---

Here is one line of what the Observable Cafe shows a collector that asks for its current values:

```text
cafe_coffees_sold_total{drink="latte"} 15
```

That is the **Prometheus exposition format**, named after Prometheus,
the open source monitoring system that first introduced it.
It's the one this course uses. You'll also see it called the Prometheus text format.
It is deliberately simple: one line per value, readable by a person, parseable by a machine.

The metric name and the label should look familiar: the notebook has been naming things this format's way.

::details-box
---
:summary: 🏛️ Where the format comes from
---

**Prometheus** is an open source monitoring system: it collects metrics, stores them, and lets you query them and alert on them.
It was built at SoundCloud starting in 2012, and in 2016 it joined the Cloud Native Computing Foundation (CNCF) as its second project, after Kubernetes.

Its ideas trace back to Borgmon, Google's internal monitoring system;
Google's own SRE book notes how much the two have in common.
Borgmon collected from applications that listed their internal variables as plain text,
one per line, all fetched with a single HTTP request.
That's the exposition format, in one sentence.

That plainness is a big part of why Prometheus caught on.
The monitoring systems of the time spoke binary protocols or
needed a vendor's agent to read anything out of an application.
With Prometheus, anyone could open `/metrics` in a browser and read what the application was measuring,
with no tooling in between.
A format that a person can read and a machine can parse turned out to be exactly the middle ground that humans and machines needed.

The format has been stable since 2014, and it has outgrown the tool that defined it.
VictoriaMetrics, vmagent, and most other monitoring tools read it,
and hundreds of exporters and client libraries write it.

**OpenMetrics** later set out to turn it into a standalone, vendor-neutral standard: the same format,
made stricter, with a few additions.
In 2024 the separate project was folded back into Prometheus, where OpenMetrics 2.0 is being drafted.
::

### Reading a sample line

The format calls a line like this a **sample line**: it becomes a sample once a collector reads it and
stamps the time.
Read it from left to right:

::image-box
---
:src: __static__/sample-line.svg?v={{ now | unixEpoch }}
:alt: 'The sample line split into its parts: metric name cafe_coffees_sold_total, label set {drink="latte"}, value 15'
---

A sample line: metric name, label set, value
::

| Part | In the line | Rule |
|---|---|---|
| Metric name | `cafe_coffees_sold_total` | Letters, digits, and underscores. No spaces. |
| Label set | `{drink="latte"}` | Optional. Comma-separated `name="value"` pairs inside braces. Values are always quoted. |
| Value | `15` | A number. Whole numbers print without a decimal point; `21.5` and `-3` are fine too. |

Two labels look like this:

```text
cafe_coffees_sold_total{drink="latte",roast="dark"} 9
```

No labels look like this:

```text
cafe_inside_temperature_celsius 23
```

### Where's the time?

In the last module, a labeled sample had four parts: timestamp, metric name, label set, value.
The line gives you three. There is no timestamp.

::image-box
---
:src: __static__/notebook-vs-exposition.svg?v={{ now | unixEpoch }}
:alt: 'The notebook sample 11:00 coffees_sold_total drink="latte" 15, part by part, above the line the cafe serves at /metrics: a metric name, label set, and value, but no timestamp, which the collector adds'
---

A notebook sample and the line the cafe serves: the time comes from the collector
::

The producer leaves it out on purpose. It reports the value it holds right now,
and it doesn't know when that value will be read.
Whoever reads the value knows exactly when they read it,
so **the collector stamps the sample with the time of the reading**.
That's what you did with the notebook: you checked the clock, not the register.

The machine's reading has a name you'll use for the rest of the module: a **scrape**,
and the time it stamps is the **scrape time**.
You'll see stamped samples in the next lesson.
For now, the point is that the missing field is not a gap in the format.
It's the collector's job.

::remark-box
The format does allow a timestamp at the end of a line, in milliseconds.
Producers that report measurements taken elsewhere, or earlier, use it.
An application reporting its own current state almost never does.
::

### Why the `cafe_` prefix?

In the notebook, the metric was `coffees_sold_total`. The cafe publishes it as `cafe_coffees_sold_total`.

The prefix says **who owns the metric**.

::image-box
---
:src: __static__/sample-line-prefix.svg?v={{ now | unixEpoch }}
:alt: 'The sample line with cafe_ marked as the prefix of the metric name'
---

The prefix is part of the metric name
::

In a monitoring system, the cafe's metrics sit next to metrics from every other producer:
the host it runs on (`node_...`),
the web server in front of it (`nginx_...`), and the monitoring tools themselves.
A prefix keeps them apart and makes a metric name findable when you don't remember it exactly.

The convention is to start a name with what produced it: an application,
a component, or the protocol or library the measurement belongs to.
You'll see `http_requests_total` later without an application prefix,
because `http` is the thing being measured, not the application measuring it.

The suffixes work the same way. `_total` says running total, `_celsius` says the unit,
and both have been in the names since Module 2.
Owner, unit, and kind all live in the metric name, because people read names and people type them into queries.
The format could have moved each of those into a label of its own, and it deliberately didn't: `cafe_coffees_sold_total` tells you everything at a glance,
and `coffees_sold{namespace="cafe",type="total"}` makes you work for it.

::remark-box
The notebook lines in this course keep the short names.
Whenever you're reading real output from the cafe, expect the `cafe_` prefix.
::
