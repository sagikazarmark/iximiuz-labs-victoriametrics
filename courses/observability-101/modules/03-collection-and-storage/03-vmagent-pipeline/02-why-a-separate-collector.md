---
kind: unit

title: Why a Separate Collector

name: why-a-separate-collector
---

The first lesson had two roles: a producer that shows its current values, and a collector that reads them on a schedule and stamps the time.
The collector also kept the samples, which is what VictoriaMetrics has been doing ever since.

Pull those two jobs apart and the picture gets a third box:

| Role | In the lab | Job |
|---|---|---|
| **Producer** | The cafes | Measure, keep the current value, show it on request |
| **Collector** | vmagent | Fetch samples on a schedule, stamp them with the time, pass them on |
| **Storage** | VictoriaMetrics | Keep the samples and answer questions about them |

::image-box
---
:src: __static__/collection-roles.svg?v={{ now | unixEpoch }}
:alt: 'vmagent asks the cafe and a web service for their current values, stamps them with its own clock, and hands the samples to storage, which adds each sample to its time series'
---

The collector sits between the producers and storage, and the time still comes from its clock
::

### Why put a collector in between?

An application could send its numbers straight to the database, but then every service would need the database's address, credentials, and retry logic,
and nobody would notice a service that went quiet. A collector fixes both: applications only expose their current values,
and the collector works from a list of what *should* exist, which is where `up` came from in the scraping lesson.

Those are reasons to have a collector at all, and VictoriaMetrics' built-in scraper already covers both.
The reasons to make it a *separate process* come from the fact that collection and storage fail differently, scale differently, and usually live in different places.
Put them in one process and every difference becomes a compromise:

| Concern | One process collects and stores | A separate collector |
|---|---|---|
| **Storage restarts or goes down** | Scraping stops with it. Samples from that window are never taken. | The collector keeps scraping and holds the samples until storage is back. |
| **Where it has to run** | Somewhere that can reach every producer *and* serve every query | Next to the producers. Storage sits wherever is convenient. |
| **Many networks** | One process has to reach into all of them | One small collector per network or cluster, all sending to one storage |
| **Scaling** | Scraping and storing compete for the same CPU and memory | Each scales on its own |
| **Policy** (dropping, renaming, limits) | Applied after the data has crossed the network | Applied before it leaves |

vmagent is that separate collector.
It scrapes with the same configuration format you read in the scraping lesson, and it records the same `up` and `scrape_*` metrics.
What it adds is everything between taking a sample and storing it.

### What vmagent owns

Its work falls into three jobs:

1. **Collect.** Know the targets and scrape them on schedule.
2. **Process.** Add the collector's labels, `job` and `instance`. Apply policy: keep, drop, or rewrite samples. In this lab the policy is "keep everything," and it stays that way until much later in the course.
3. **Forward.** Batch samples, send them to storage, retry when storage doesn't answer, and hold them in the meantime.

### Where vmagent stops

Two things vmagent does not do, and the boundary matters for the rest of the course.

**It keeps no history.** A sample that storage has acknowledged is gone from vmagent.
Restart vmagent and nothing you've stored is affected.

**It answers no queries.** There's no way to ask vmagent "what was the temperature at 09:00?"
Its HTTP endpoints report on its own work: which targets, how healthy, how much is waiting to be sent.

::remark-box
A collector next to the producers and a database somewhere central is the shape most real setups take.
Single-node VictoriaMetrics scraping on its own is a fine way to start, and a fine way to run something small. It's the first thing people split once a setup grows.
::
