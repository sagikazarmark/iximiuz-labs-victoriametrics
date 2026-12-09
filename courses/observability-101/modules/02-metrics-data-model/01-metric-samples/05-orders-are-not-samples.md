---
kind: unit

title: Orders Are Not Samples

name: orders-are-not-samples
---

Your cash register records every order with all of its details:

- when the order was placed
- what drink was ordered
- how much was charged
- and so on

A metric sample keeps none of that.
All you know is the total number of coffees sold at a given time.

This is both a strength and a limitation.
Metrics are cheap to collect and store precisely because they keep so little.
But the individual events are gone: you can't tell which order was placed when, or how many drinks one customer bought.

Metrics are great for spotting trends and patterns, and for noticing when something breaks the pattern.
They don't answer every question, though: when you need the details of a single event, you need another signal (logs, for example).

Still, because they are cheap and give you a quick overview of the current state,
metrics are the first thing worth investing in, whether you run a coffee shop or dozens of applications.

::remark-box
The next lesson shows how metrics can keep _some_ detail about the observed events.
::
