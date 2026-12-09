---
kind: unit

title: Summary

name: summary
---

In this lesson, you gave a collector its list, watched it do the job you did by hand in the last one, and broke it on purpose.

**Key takeaways**:

- **VictoriaMetrics** did the whole collector job by itself: it scraped the cafes and kept the samples. Its list of targets is a Prometheus **scrape configuration**, re-read on `/-/reload`.
- `/api/v1/export` reads collected samples back exactly as they are: an identity (every label, the metric name included as `__name__`), a timestamp, and a value. The metric type isn't part of a stored sample.
- A **scrape** is one fetch of a metrics endpoint. The **scrape cycle** pairs a producer that updates continuously with a collector that observes periodically. A scrape collects state, never events. The collector starts every exchange: that's **pull**.
- A **scrape target** is an address and a **metrics path**. Targets doing the same job form a **job**; each one is an **instance**.
- The collector adds `job` and `instance` to every sample it scrapes. They are part of the stored series identity, so one metric on the endpoint is one series per instance in storage.
- The **scrape interval** sets the sampling frequency; the **scrape timeout** turns a slow scrape into a failed one. A shorter interval shrinks the gaps between samples and never closes them.
- Stored volume is **series × frequency × retention**, counted in samples. The bytes depend on compression, so they get measured, not computed.
- The collector writes **`up`** for every scrape of every target, next to `scrape_duration_seconds` and `scrape_samples_scraped`. `up=1` means the fetch worked, not that the application does.
- A failed target shows up three ways: `health: down` and `lastError` in the targets API, `up=0` in storage, and no new samples for the target's own series.

So far one process has scraped the cafes *and* kept what it scraped. That works, and it's how plenty of small setups run.
It stops working the moment the collector has to sit somewhere the database can't, or the database goes down while the cafes keep selling.

The next lesson puts a separate collector between the cafes and the database.
