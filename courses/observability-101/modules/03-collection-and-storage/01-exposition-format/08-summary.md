---
kind: unit

title: Summary

name: summary
---

In this lesson, you learned the format that lets a machine collect metrics instead of a person.

**Key takeaways**:

- Writing samples by hand fails because **a person is the collector**. Automatic collection is more reliable, faster, wider, and it doesn't go home.
- Collection has two roles: the **producer** measures and shows its current values, the **collector** reads them on a schedule and stamps the time. Automating it means replacing the collector with a machine; the producer stays as it was.
- A machine needs the producer to meet it halfway, cheaply. The two agree on an **exposition format**: the producer writes its measurements in it, the collector reads them.
- The **Prometheus exposition format** is one sample per line: name, optional label set, value. `# HELP` documents a metric, `# TYPE` declares how its values behave.
- A **metrics endpoint** returns a **snapshot** of every series' current value. It has no history and no timestamps. The collector adds the **scrape time**.
- Counting stays with the producer: it keeps running totals, and the collector only takes periodic readings of them.
- An application prefix like `cafe_` says who owns a metric.

You read `/metrics` by hand, twice. A real collector does the same thing on a schedule,
every few seconds, for every endpoint it knows about.

That's the next lesson.
