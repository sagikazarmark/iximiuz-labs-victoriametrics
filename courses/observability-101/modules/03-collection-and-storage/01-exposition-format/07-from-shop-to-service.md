---
kind: unit

title: From Shop to Service

name: from-shop-to-service
---

The cafe is already software: an HTTP service with a `/metrics` endpoint.
So this time the mapping is short.

| | Coffee shop | Web service |
|---|---|---|
| **The producer** | The cafe application | The checkout service |
| **The format** | Prometheus exposition format at `/metrics` | Prometheus exposition format at `/metrics` |
| **A sample line** | `cafe_coffees_sold_total{drink="latte"} 2` | `http_requests_total{route="/checkout",status="200"} 2` |

Here are the three labeled samples from the labels lesson, written the way a service would serve them:

```text
# HELP http_requests_total Requests handled since the process started.
# TYPE http_requests_total counter
http_requests_total{route="/checkout",status="200"} 2
http_requests_total{route="/checkout",status="500"} 2
http_requests_total{route="/menu",status="200"} 1
```

Same grammar, same metadata, same rule about what's missing: no timestamps, no history, just the current counts.
"Since the process started" is the service's version of "since the café opened."
