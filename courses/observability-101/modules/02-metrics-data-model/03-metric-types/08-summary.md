---
kind: unit

title: Summary

name: summary
---

In this lesson, you learned how **metric types** describe how measurements were produced and which operations preserve their meaning.

**Key takeaways**:

- **Counter:** `coffees_sold_total` with `drink="latte"` preserves accumulated latte sales so you can ask about reset-aware change over time
- **Gauge:** `customers_in_shop`, `milk_liters`, and temperature preserve current state that may rise or fall
- **Neither:** request duration fits neither type (will be covered later in the course)
- **Valid math:** an operation is useful only when the metric type and the unit support the question: differences for counters, the latest, lowest, highest, or average sample for gauges, and sums only for values that share a unit
- The same steps work for a web service: a coffee sale becomes a completed request (counter), customers being served become requests in flight (gauge), and order duration becomes request duration (neither).

That concludes the basics of the metrics data model.
The following modules will focus on the practical aspects of exposing and collecting metrics.
