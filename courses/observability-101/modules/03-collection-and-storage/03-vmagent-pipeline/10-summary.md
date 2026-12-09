---
kind: unit

title: Summary

name: summary
---

In this lesson, you split collection out of the database, moved a scrape job between collectors without breaking a series, and watched the collector survive losing its storage.

**Key takeaways**:

- A collection pipeline has three roles: the **producer** shows its current values, the **collector** fetches and stamps them, **storage** keeps them. The collector in between keeps applications ignorant of storage and knows what should exist.
- Collection and storage fail, scale, and sit differently, so most setups run them as separate processes. **vmagent** is the collector: it **collects** (targets, scrapes), **processes** (collector labels, policy), and **forwards** (blocks, retries, queue). It keeps no history and answers no queries.
- The scrape configuration is portable. The same file moved from VictoriaMetrics to vmagent, the `job` and `instance` labels came with it, and the stored series continued as if nothing had happened.
- **Remote write** is how a collector hands samples to storage: batched, compressed, pushed over HTTP. It is not an instrumentation protocol and not a query protocol.
- When storage doesn't answer, vmagent retries with growing delays and holds the blocks in a **persistent queue** on disk. Samples keep their scrape time, so an outage leaves no gap in the record.
- **A queue is not storage.** It survives restarts and can't be queried. It buys time, not answers.
- vmagent's **process metrics** live on its own `/metrics`; the **per-target metrics** travel to storage with the samples. Config, targets, process, storage: four surfaces, one inspection sequence.

Every sample so far came from a producer that sits still and waits to be scraped.
The last lesson of this module starts with one that doesn't.
