---
kind: unit

title: From Shop to Service

name: from-shop-to-service
---

The lab runs one vmagent next to two cafes and a database on the same machine. Production stretches that picture without changing it.

| | Coffee shop lab | Production |
|---|---|---|
| **Where vmagent runs** | Same machine as the cafes | Inside each cluster or environment, next to the producers |
| **Targets** | Two static addresses | Hundreds, found through service discovery |
| **Inputs** | Two scrapes | Scrapes, plus pushes from batch jobs and services, which the next lesson covers |
| **Output** | One VictoriaMetrics on the same machine | Central storage, often in another network |
| **Queue** | A few kilobytes during a fifty-second outage | Gigabytes during a real one, sized on purpose |

One detail from that table deserves a closer look.

**One collector per environment** is the usual shape because vmagent has to reach its targets, and storage doesn't have to.
A vmagent in each cluster scrapes locally, applies that cluster's policy, and pushes across the boundary by remote write.
The next lesson returns to collecting locally and forwarding to central storage when choosing between pull and push.

The responsibilities don't move. Collect, process, forward; keep no history, answer no queries.
