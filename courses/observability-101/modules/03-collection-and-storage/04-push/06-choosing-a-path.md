---
kind: unit

title: Choosing a Path

name: choosing-a-path
---

Three hops, three sets of trade-offs. Side by side:

| | Pull (scrape) | Direct push | Remote write |
|---|---|---|---|
| **Example** | vmagent → cafe | stocktake → vmagent | vmagent → VictoriaMetrics |
| **Initiator** | Collector | Producer | Collector |
| **Who must reach whom** | Collector reaches the producer | Producer reaches the collector | Collector reaches storage |
| **Producer lifetime** | Long-running | Any, including seconds | Long-running |
| **Liveness evidence** | `up`, target status, for free | None unless the producer builds it | Collector-side queue and error metrics |
| **Who retries** | Collector, next interval | Producer | Collector, from its queue |

The choice is rarely about preference. It falls out of four questions about the workload:

1. **Can the collector reach it?** If not, something on the producer's side has to push: the producer itself, or a collector running next to it.
2. **Is it there long enough to be scraped?** A batch job that lives for seconds has to push.
3. **Do you need to know when it goes quiet?** Pull answers this for free. Push makes you design for it.
4. **Who should own the schedule and the retries?** Pull keeps both in one place, the collector's config. Push spreads them across every producer.

### Three workloads

Apply the questions:

| Workload | Reachable? | Long-lived? | Path |
|---|---|---|---|
| The cafe, or any long-running API service | Yes | Yes | **Pull.** Expose `/metrics`, add it as a target, get `up` for free. |
| The stocktake, or a nightly report job | Not when it matters | Seconds | **Direct push.** Send the result on exit; design a freshness check. |
| Services in a branch office the central collector can't dial into | No | Yes | **Push, from a local collector.** Run vmagent there: it scrapes locally (pull, with `up`) and forwards by remote write (push, across the boundary). |

The third row is the shape to remember. Reachability rarely runs the same way everywhere,
so the usual answer isn't pull *or* push. It's pull where the collector can reach, and push across the boundaries where it can't.

::details-box
---
:summary: 🏛️ Is push coming back?
---

The history box at the start of this lesson ended with pull winning. Two honest observations about where things stand now.

**Between tiers, push already won.** Remote write is a push, and it's how Prometheus-compatible collectors reach storage.
The moment your setup has more than one box, the collector-to-storage hop is a push, and nobody argues about it.

**At the edge, it's a choice again.** OpenTelemetry, the instrumentation standard most new code uses, sends metrics with OTLP (the OpenTelemetry Protocol), which is push by design:
the SDK, the OpenTelemetry library inside the application, exports to a collector on a schedule. Serverless functions and batch jobs never fit pull.
Neither does anything behind a network boundary the collector can't cross.

VictoriaMetrics' answer is to accept both. vmagent and VictoriaMetrics scrape `/metrics`, and they also receive pushed lines in the exposition format, remote write, OTLP, and the older push formats from Influx, Graphite, OpenTSDB, and DataDog.
The choice of direction stops being a choice of vendor.

Prometheus' own tool for batch jobs like the stocktake is the **Pushgateway**, a small service that holds pushed samples so Prometheus can scrape them.
It works, and it comes with its own set of staleness problems. vmagent accepting the push directly is the simpler shape, which is why this lab doesn't use one.
::
