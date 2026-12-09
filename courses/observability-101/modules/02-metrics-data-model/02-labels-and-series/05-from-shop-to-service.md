---
kind: unit

title: From Shop to Service

name: from-shop-to-service
---

Back to the web service. The steps are the same.

| | Coffee shop | Web service |
|---|---|---|
| **The question** | Which drinks sell? | Which pages get traffic, and how many requests fail? |
| **The category** | Drink | Route and status code |

In the previous lesson, you counted every line of the access log to get `http_requests_total`.
A minute later the log has grown to five lines. Take a closer look at them:

```text
10.0.0.5 - - [26/Aug/2026:09:00:01 +0000] "GET /checkout HTTP/1.1" 200 512
10.0.0.8 - - [26/Aug/2026:09:00:03 +0000] "GET /checkout HTTP/1.1" 200 512
10.0.0.5 - - [26/Aug/2026:09:00:04 +0000] "POST /checkout HTTP/1.1" 500 87
10.0.0.9 - - [26/Aug/2026:09:00:08 +0000] "GET /menu HTTP/1.1" 200 2048
10.0.0.5 - - [26/Aug/2026:09:00:11 +0000] "POST /checkout HTTP/1.1" 500 87
```

Each line has the route (`/checkout`, `/menu`) and the status code (`200`, `500`).
Those are the drink on the ticket: a category every request belongs to.

Count the lines by category instead of all at once, and you get labeled samples.
Same trick as `wc -l`, but counting only the matching lines:

```bash
grep -c '/checkout HTTP/1.1" 200' /var/log/nginx/access.log
```

| Time | Metric name | Labels | Value |
|---|---|---|---:|
| 09:01 | `http_requests_total` | `route="/checkout"`, `status="200"` | 2 |
| 09:01 | `http_requests_total` | `route="/checkout"`, `status="500"` | 2 |
| 09:01 | `http_requests_total` | `route="/menu"`, `status="200"` | 1 |

Three series under one metric name.
Add them up and you get `5`, the same number `wc -l` gives you for this log.
Look at one, and you can tell that checkout is failing half the time.

**The trap is here too.**
The access log also records who sent the request (the client IP), and a real service attaches a request ID to every line.
Those identify one request, so they don't belong in a label:
`client_ip` and `request_id` would create a series per visitor or per request.

Route and status are bounded: a service has a fixed set of routes, and HTTP has a few dozen status codes.

::remark-box
One catch with routes: the label needs the route _pattern_, not the actual URL.
`/orders/1001`, `/orders/1002`, and so on are one route (`/orders/{id}`),
but as raw URLs they're an unbounded value set with an order ID hiding inside.
You'll learn how to deal with this later in the course.
::

Side by side:

| | Coffee shop | Web service |
|---|---|---|
| **The category** | `drink` | `route`, `status` |
| **A labeled sample** | `coffees_sold_total` with `drink="latte"` | `http_requests_total` with `route="/checkout"`, `status="200"` |
| **Number of series** | One per drink | One per route and status combination |
| **The trap** | `order_id`, `customer_id` | `request_id`, `client_ip`, raw URLs |
