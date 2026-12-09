---
kind: unit

title: Overview

name: overview
---

You fetched the cafe's endpoint by hand, twice, and read the numbers off it.
A machine can do that on a schedule, for every endpoint it knows about, without being asked.

In this lesson, that machine is **VictoriaMetrics**, the time series database this course is built around.
It does the whole collector job from the last lesson by itself:
it fetches the endpoint, stamps each snapshot with the time, and keeps the samples.

You'll point it at one cafe, add a second, and then break one on purpose.

**Objectives:**

- Write a scrape configuration and read the collected samples back
- Explain the scrape cycle without confusing scrapes with the events they observe
- Define scrape target, metrics path, job, instance, scrape interval, and scrape timeout
- Explain where `up` comes from and what it does not prove
- Diagnose a stopped target from the collector's target status
