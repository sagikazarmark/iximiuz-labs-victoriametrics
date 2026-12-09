---
kind: unit

title: From Shop to Service

name: from-shop-to-service
---

The coffee shop is a model. Let's take the same steps with a web service.

| | Coffee shop | Web service |
|---|---|---|
| **The question** | Coffee sales trends | Service traffic trends |
| **The observable quantity** | Coffees sold | Requests handled |

Where can you see requests? Most web servers write one line to an **access log** for every request they handle:

```text
10.0.0.5 - - [26/Aug/2026:09:00:01 +0000] "GET /checkout HTTP/1.1" 200 512
10.0.0.8 - - [26/Aug/2026:09:00:03 +0000] "GET /checkout HTTP/1.1" 200 512
10.0.0.5 - - [26/Aug/2026:09:00:04 +0000] "POST /checkout HTTP/1.1" 500 87
```

So the simplest observation you can make is counting the lines in that file:

```bash
wc -l < /var/log/nginx/access.log
```

**The metric:** Name it the same way as the shop's metric: `http_requests_total`.
The `_total` suffix says it's a running total: requests handled since the log file was created.

**The sample:** Look at the clock, count the lines, and write both down:

```text
09:00 http_requests_total 3
```

**Samples over time:** Count the lines every hour, and you get the same kind of table as in the shop:
a slow start, a lunch rush, and a quiet afternoon.

**Log lines are not samples.** Each access-log line describes one request: who sent it, which page they asked for, and whether it worked.
That's the web service's order ticket (event log).
The sample keeps only the count.

Side by side:

| | Coffee shop | Web service |
|---|---|---|
| **Where events are recorded** | Cash register | Access log |
| **The metric** | `coffees_sold_total` | `http_requests_total` |
| **A sample** | `09:00 coffees_sold_total 3` | `09:00 http_requests_total 3` |
| **One event** | One order | One access-log line |

::remark-box
Counting log lines isn't how production services measure traffic.

But it's a real observation you can make with nothing more than a web server and `wc -l`,
and it already tells you something.

If the count is usually around 10,000 by noon and today it's below 1,000, something is wrong.
You don't know what yet, but you know to look.
::
