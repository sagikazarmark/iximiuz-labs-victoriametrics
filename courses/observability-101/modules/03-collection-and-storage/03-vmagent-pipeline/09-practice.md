---
kind: unit

title: 'Practice: Diagnosing the Pipeline'

name: practice
---

A missing sample doesn't tell you which part of the pipeline failed.
For each situation below, choose an interface to inspect, name the evidence you'd look for, and explain what it would establish.
Try both before opening the answers. These are hypothetical incidents; you don't need to stop any services.

### Healthy targets, missing samples

Both cafe targets are healthy in vmagent's targets API, but no new samples appear in storage.
Where would you look next? Would `up=1` rule out a pipeline problem?

::details-box
---
:summary: Check your reasoning
---

Inspect vmagent's `/metrics` on port `8429`. A growing `vmagent_remotewrite_pending_data_bytes`
and increasing retry or error counters point to a forwarding problem.
The counters must be increasing: a nonzero total can be left over from an earlier outage.

`up=1` establishes that a scrape succeeded, not that storage received its samples.
That was the storage outage's pattern: successful collection, blocked delivery.
The queue and retries tell you where to investigate; they don't establish why delivery failed.
::

### One cafe goes quiet

Riverside's series have stopped receiving samples, while Central's continue to arrive every ten seconds.
Which interface would you inspect first? What would you check before concluding that Riverside has stopped?

::details-box
---
:summary: Check your reasoning
---

Inspect vmagent's `/api/v1/targets` on port `8429` and find `instance="localhost:8090"`.
Read `health`, `lastScrape`, and `lastError`.

If the target is down, `lastError` distinguishes a refused connection from a timeout or an HTTP error.
A refused connection would match the stopped-cafe experiment; missing samples alone don't establish that cause.
If Riverside isn't in the target list, check `/etc/vmagent/vmagent.yml` for its address.

Central's arriving samples show that the shared forwarding path is delivering data.
That makes Riverside's configuration and scrape status a useful starting point, rather than assuming storage is down.
::
