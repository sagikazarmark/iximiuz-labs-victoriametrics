---
kind: unit

title: Push vs Pull

name: push-vs-pull
---

"Push" gets used for everything that isn't a scrape, and that hides a distinction you'll need in a minute.

Every hop in a metrics pipeline has three parts:

- a **sender**, which has the samples
- a **receiver**, which wants them
- an **initiator**, which opens the connection

In pull, the receiver initiates: vmagent opens a connection to the cafe and the cafe answers.
In push, the sender initiates: the stocktake opens a connection to vmagent and hands over its lines.

That's all "direction" means. It says who starts. It says nothing about what travels over the connection.

::details-box
---
:summary: 🏛️ Before pull, everything pushed
---

Pull may look like the natural default after the last two lessons, but for a long time it wasn't.

The monitoring systems that came before Prometheus mostly worked the other way round.
Graphite received plain-text lines that applications and agents sent to it over TCP.
StatsD took UDP packets fired from inside the application. collectd shipped readings from each host to a central server.
In every case, the producer knew the address of the monitoring system and was responsible for delivering to it.

Prometheus chose pull instead, for operational reasons: a collector that knows every target can tell "down" from "silent" (that's `up`),
and anyone can `curl` a target to see exactly what the collector sees.

The piece that made this the cloud-native default was Kubernetes.
In a cluster, containers come and go by the minute, and nobody can maintain a list of addresses by hand.
Prometheus asks the cluster for the list instead: service discovery, from the scraping lesson. That's why "expose `/metrics` and let something scrape it" is the shape almost every cloud-native application takes.

Push never went away, though. The rest of this lesson is about the cases where it's still the right shape.
::

### Three hops, two directions

Here is the whole pipeline you've built so far, plus the one you're about to add.
The arrows in the table show where samples travel:

| Sample path | Who starts the connection? | Pull or push? | Format and method |
|---|---|---|---|
| cafe → vmagent | vmagent | **Pull** | Prometheus exposition format, HTTP GET |
| stocktake → vmagent | stocktake | **Push** | Prometheus exposition format, HTTP POST |
| vmagent → VictoriaMetrics | vmagent | **Push** | Remote write, HTTP POST |

::image-box
---
:src: __static__/three-hops.svg?v={{ now | unixEpoch }}
:alt: 'Arrows start at the side that opens the connection: vmagent pulls from the cafe and pushes to VictoriaMetrics, and the stocktake pushes to vmagent'
---

Samples always travel toward storage; who opens the connection differs per hop
::

Two of the three hops push, and they have almost nothing else in common.
One is a producer handing a collector two lines of text.
The other is a collector streaming every sample it has to storage in a compact binary batch.

Keep the two questions apart:

1. **Who starts?** Pull or push.
2. **What format?** The exposition format, remote write, or one of a dozen others.

You've already seen one push: remote write, from vmagent to storage. The next unit does the other kind, a producer pushing its own samples, in a format you already read fluently.
