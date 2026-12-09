---
kind: unit

title: Summary

name: summary
---

In this lesson, you collected from a producer that isn't there to be scraped, and found out what that costs.

**Key takeaways**:

- **Push** means the sender initiates. It says who starts, not what travels: the stocktake pushes two lines of the same exposition format vmagent scrapes.
- vmagent's `/api/v1/import/prometheus` endpoint accepts pushed text. The receiver stamps the time, and the sample carries exactly the labels the sender wrote: no `job`, no `instance`.
- **The producer owns delivery.** If the push fails, nobody retries for it.
- **A stored value is not a live producer.** Pushed series have no `up`. Freshness has to be designed in: a schedule to check, or a heartbeat.
- Once the collector has added its labels, scraped and pushed samples go through the same stages. Storage can't tell which door a sample came through, except by the labels it carries.
- Choose the path from the workload: reachability, lifetime, liveness evidence, and who should own retries. The usual answer is pull where the collector can reach, push across the boundaries where it can't.

Here is the whole module, in one table:

| Component | Owns |
|---|---|
| Central and Riverside cafes | Measure; serve the exposition format at `/metrics` |
| `cafe-stocktake` | Measure once; push the exposition format to vmagent; exit |
| vmagent | Know the targets; scrape and accept pushes; stamp time; add `job` and `instance`; queue; forward by remote write |
| VictoriaMetrics | Persist; retain; read back (and, in a small setup, scrape on its own) |

Every sample in storage is now a name, a label set, a value, and a time, sitting in an index that can find it fast.
What you can't do yet is ask a question of it: how many lattes per minute, which cafe is warmer, what fraction of scrapes failed.

That's the next module.
