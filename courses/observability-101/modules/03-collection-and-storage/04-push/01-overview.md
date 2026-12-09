---
kind: unit

title: Overview

name: overview
---

Once a week, someone counts the beans on the shelf.

It takes two minutes with a scale, and the number matters: it decides the next order,
which is the very first question this course asked about the shop.
So it should be a metric. Say `cafe_stocktake_beans_grams`, one series per roast.

Now try to collect it the way you collected everything else.

The count isn't kept by a running process with a `/metrics` endpoint.
It's produced by a **batch job**: a program that starts, does one thing, and exits.
(Nothing to do with the `job` label from the scraping lesson; it's the everyday meaning of the word.)
In the playground it's a script that runs for a second. In a real shop it's a person with a clipboard, or a scheduled command.
By the time the collector comes around for its scrape, there's nothing there to scrape.

Pull depends on the target being reachable when the collector calls.
The stocktake is reachable for about a second, once a week.
That's the gap this lesson fills.

**Objectives:**

- Explain push as a delivery direction, and name the sender and receiver of each hop in the pipeline
- Send one text-format sample to vmagent and read it back from storage
- Explain why a pushed value proves delivery but not liveness, and why pushed series have no `up`
- Choose pull, direct push, or a local collector with remote write for a workload from its shape, not from tool preference
