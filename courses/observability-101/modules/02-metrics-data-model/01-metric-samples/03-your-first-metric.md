---
kind: unit

title: Your First Metric

name: your-first-metric
---

It's time to start collecting data!

You don't need fancy equipment or a monitoring system to make observations:
pen and paper are a perfect starting point.

You already decided what to measure: **coffee sales**.
This is going to be your first **metric**.

A **metric** is a named measurement:

- the name says **what** is being measured
- each recorded value says how much

Monitoring systems have a few conventions for metric names,
and this course follows them from the start so they look familiar later on.
Here is your metric's name:

```
coffees_sold_total
```

- Lowercase words, joined with underscores.
- The name says what is measured (coffees sold), not how or where.
- The `_total` suffix marks a **running total**: a number that only goes up as more coffees are sold.

::details-box
---
:summary: Why _total and not _count?
---

In everyday language the two words mean roughly the same thing, but monitoring systems reserve `_count` for something else:
the number of measurements taken, which you'll meet later in the course.

Running totals end in `_total`. Sticking to the convention keeps the two apart.
::

::remark-box
Don't worry about naming yet: you'll learn how to design clear metric names later in the course.
::

Here is the plan: every now and then, you look at the cash register and write down how many coffees have been sold since the shop opened.

Let's do that now: start the playground (if you haven't already).
Once it's running, you should see your virtual coffee shop: **the Observable Cafe**.

The cafe has two panels: the **menu**, one card per coffee type, and your **notebook**, where your measurements go.

Clicking on a coffee sells one. Go ahead and make a few sales.

::simple-task
---
:tasks: tasks
:name: verify_sample_sales
---
#active
Sell at least three coffees in Observable Cafe.

#completed
The cafe has recorded at least three sales.
::

Click the **Observe now** button.

**Congratulations!** You have recorded your first observation.

A new line appeared in the notebook: the time, and `Coffees sold:` followed by your count.
That's the human way to write it down. A monitoring system records the very same observation like this:

::image-box
---
:src: __static__/sample.svg?v={{ now | unixEpoch }}
:alt: 'A sample'
---
::

Same information, stricter format. It has three parts:

| In your notebook | In a monitoring system | Meaning |
|---|---|---|
| The time | `09:00` | **Timestamp**: when the observation was made |
| "Coffees sold" | `coffees_sold_total` | **Metric name**: what was measured |
| Your count | `3` | **Value**: how many coffees were sold since opening |

(Your time and count will differ, of course.)

One recorded value of a metric at one point in time is called a **sample**.

::remark-box
Monitoring systems such as Prometheus and VictoriaMetrics call this a **sample**. OpenTelemetry, a standard for collecting telemetry, calls the same thing a **data point**.

This course uses **sample**.
::

A single sample isn't very useful on its own: it tells you what the value was at 09:00, and nothing more.

To learn anything from it, you need more samples.
