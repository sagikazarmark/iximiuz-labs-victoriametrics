---
kind: unit

title: Overview

name: overview
---

Since the scraping lesson, one process has done two jobs.
VictoriaMetrics scrapes the cafes, and VictoriaMetrics keeps what it scraped.

That's fine until the two jobs want different things.
Restart the database, and nobody is scraping while it's down: those samples never exist.
Put the cafes in a network the database can't reach, and there's nothing to scrape from.
Scale up to a thousand targets, and the scraping competes with the storing for the same CPU.

This lesson gives collection a process of its own: **vmagent**, the collector from the VictoriaMetrics family.
By the end of it, the lab looks like this:

::image-box
---
:src: __static__/pipeline-topology.svg?v={{ now | unixEpoch }}
:alt: 'The Central and Riverside cafes are scraped by vmagent, which remote-writes everything to VictoriaMetrics'
---

The lab after this lesson, and the port each component listens on
::

**Objectives:**

- Name the three roles in a collection pipeline: producer, collector, storage
- Explain why a collector sits between producers and storage, and why it usually runs as a separate process
- Move a scrape job from one collector to another without breaking its series
- Define remote write as the transport between a collector and storage
- Explain forwarding, retries, and the on-disk queue without mistaking the queue for storage
- Tell the per-target metrics vmagent sends downstream from the metrics it reports about itself
- Trace one sale from the cafe to storage through every component
