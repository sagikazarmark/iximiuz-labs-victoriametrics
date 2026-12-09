---
kind: unit

title: Summary

name: summary
---

In this lesson, you learned about the kind of data monitoring systems collect: **metrics**.

**Key takeaways**:

- Measuring starts with a question. The question leads to the **observable quantity**.
- A **metric** is a named measurement. Its name says what is measured, like `coffees_sold_total`.
- A **sample** records one observation: metric name, value, and timestamp. Repeating the observation makes change visible.
- A sample is not an **event record**. It keeps the running total the events produced, not the events themselves.
- The same steps work for a web service: coffees sold becomes requests handled, the cash register becomes the access log, and `coffees_sold_total` becomes `http_requests_total`.

Right now, the notebook can only tell you how many coffees were sold.
The next lesson adds a way to keep a few more bits of information with each sample.
