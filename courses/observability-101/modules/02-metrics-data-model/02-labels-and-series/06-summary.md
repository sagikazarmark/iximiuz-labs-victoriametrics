---
kind: unit

title: Summary

name: summary
---

In this lesson, you learned how labels add detail to metrics without turning them back into a pile of events.

**Key takeaways**:

- A **label** is a key-value pair attached to a metric. It keeps a category of events (which drink), not the events themselves.
- A **time series** is a sequence of samples with the same metric name and label set. Change either one and you have a different series.
- **Cardinality** is the number of series. Every new label multiplies the ceiling: 4 drinks x 2 roasts x 3 sizes = up to 24 series.
- A label with **unbounded** values (`order_id`, `customer_id`) creates series forever. Labels are for categories, not identifiers.
- The same steps work for a web service: the drink becomes the route and status code, and `coffees_sold_total` with `drink="latte"` becomes `http_requests_total` with `route="/checkout"`, `status="200"`.

Metric name and labels say which series a sample belongs to.
They say nothing about how the values behave: whether they only go up, like coffees sold, or go up and down, like the number of customers in the shop.

The next lesson gives those behaviors names: **metric types**.
