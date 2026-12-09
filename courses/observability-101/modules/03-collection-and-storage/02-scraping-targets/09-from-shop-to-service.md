---
kind: unit

title: From Shop to Service

name: from-shop-to-service
---

Two cafes, one job. A production service looks the same, with bigger numbers.

| | Coffee shop | Web service |
|---|---|---|
| **The job** | `cafe` | `checkout` |
| **The instances** | `localhost:8080`, `localhost:8090` | Three replicas, one per host or container |
| **What the collector adds** | `job="cafe"`, `instance="localhost:8080"` | `job="checkout"`, `instance="10.0.3.17:8080"` |
| **Series per metric** | One per cafe | One per replica |
| **The first thing on-call looks at** | `up{job="cafe"}` | `up{job="checkout"}` |

The `instance` label is where the collector's view of the world shows up in the data.
In a cluster (a group of machines run as one platform, such as Kubernetes), it's usually an IP address and port that changes every time a replica is replaced,
which is one reason the `job` label matters: it's the stable name for "all of them."

The diagnosis is the same too. `up{job="checkout"}` is three series, two reading `1` and one reading `0`; the collector's target list says which replica failed and why.
Whether checkout is actually working is a separate question, answered by `http_requests_total{status="500"}` and its friends, not by `up`.

The one thing that doesn't scale from the shop is the list of targets.
Two addresses fit in a config file. Three hundred replicas that come and go don't,
and the collector asks the platform for them instead. That's called **service discovery**: the target list comes from the platform, not from a file.
The result is the same list of addresses, so for the lab, a static list is the honest version of the same idea.
