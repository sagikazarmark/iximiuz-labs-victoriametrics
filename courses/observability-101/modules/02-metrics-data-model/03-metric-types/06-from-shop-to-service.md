---
kind: unit

title: From Shop to Service

name: from-shop-to-service
---

An order ticket and an HTTP access-log row both describe one completed event.
The steps are the same as in the shop:

| | Coffee shop | Web service |
|---|---|---|
| **The question** | How many lattes sold in the last hour? How many customers are being served right now? | How many requests completed in the last hour? How many are in flight right now? |
| **The behavior** | Sales accumulate, customers come and go | Completed requests accumulate, in-flight requests come and go |

Here are the five requests from the previous lesson again, this time with how long each one took:

| Time | Route | Status | Duration in seconds |
|---|---|---:|---:|
| 09:00:01 | `/checkout` | 200 | 0.18 |
| 09:00:03 | `/checkout` | 200 | 0.24 |
| 09:00:04 | `/checkout` | 500 | 0.78 |
| 09:00:08 | `/menu` | 200 | 0.05 |
| 09:00:11 | `/checkout` | 500 | 1.60 |

Count the completed requests by route and status, and you get the three labeled samples from the previous lesson.
Now you can name their type: they are **counters**, one per route and status combination.

| Time | Metric name | Labels | Value |
|---|---|---|---:|
| 09:01 | `http_requests_total` | `route="/checkout"`, `status="200"` | 2 |
| 09:01 | `http_requests_total` | `route="/checkout"`, `status="500"` | 2 |
| 09:01 | `http_requests_total` | `route="/menu"`, `status="200"` | 1 |

Each completed request increments exactly one of them.

An **in-flight request gauge** answers a different question: how many requests is the application processing right now?
It increases when work starts and decreases when work finishes.
You can't count that from the access log: a row appears only after the request has completed, so the log never shows what's still running.
The application itself has to keep the number, adding one when a request starts and subtracting one when it finishes.
That's the job of instrumentation, which the course covers in a later module.

::remark-box
Duration fits neither counter nor gauge.

The metric type for duration will be covered later in the course.
::

The mapping is direct:

| Coffee shop | Web service | Type |
|---|---|---|
| Coffee sale | Completed HTTP request | Counter |
| Drink type | Route or status breakdown | Label |
| Customers currently being served | Requests currently in flight | Gauge |
| Order duration | Request duration | Neither, covered later in the course |

You pick the type the same way for the shop and the service: from the question you'll ask later.
