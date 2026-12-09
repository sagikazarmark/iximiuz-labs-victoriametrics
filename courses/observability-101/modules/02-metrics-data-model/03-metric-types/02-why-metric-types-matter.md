---
kind: unit

title: Why Metric Types Matter

name: why-metric-types-matter
---

So far, a metric value has been a number with a name, a label set, and a timestamp.
That's enough to store it. It isn't enough to read it.

Take the following samples:

| Time | Value |
|---|---:|
| 10:45 | 20 |
| 11:00 | 24 |
| 11:15 | 29 |

If the metric is `coffees_sold_total` with `drink="latte"`, the values accumulate:

- The latest sample is the running total
- The difference between two samples is what happened in between: nine lattes sold in half an hour

::image-box
---
:src: __static__/coffees-sold-accumulate.svg?v={{ now | unixEpoch }}
:alt: 'Three samples of the latte series of coffees_sold_total'
---

Each sample holds the previous total plus the lattes sold since then
::

::remark-box
Adding the samples up gives `73`, and the shop did not sell 73 lattes.

The sum is valid arithmetic and a wrong conclusion.
::

If the same metric is `indoor_temperature_celsius`, the values describe a state:

- The difference between `20` and `29` says the room warmed up
- The average, `24.3` degrees, summarizes the morning

::image-box
---
:src: __static__/temperature-state.svg?v={{ now | unixEpoch }}
:alt: 'The same three samples drawn as temperature points over time'
---

Each sample is the temperature at that moment, and the average summarizes the period
::

::remark-box
The sum is still meaningless.
::

Same values, different valid operations:

| Operation | Coffees sold | Temperature |
|---|---|---|
| Latest sample | Total sold since the count started | Current temperature |
| Difference between two samples | Coffees sold in between | How much the room warmed, rarely the question |
| Average of the samples | Meaningless | Typical temperature over the period |
| Sum of the samples | Meaningless | Meaningless |

What separates the two columns is the **metric type**.

It answers one question about a series: **do the values accumulate, or do they describe a state at the time of observation?**

That answer lives in two places:

- **In the definition.** When you decide to measure something, you decide how its values behave. The type belongs to your mental model of the metric, next to its name, unit, and labels.
- **In the interpretation.** Every calculation over the series has to respect the type. Summing values that accumulate, or subtracting values that describe state, produces a number that answers nothing.

The one place it doesn't live is **storage**.
A stored sample is still a value and a timestamp: `24` looks the same whether it counts lattes or measures degrees.
An application can declare the type when it exposes its metrics (makes them available for collection), but the sample itself carries no type,
and nothing in storage stops you from doing the wrong math.

So where do you look up the type of a metric you didn't define?
In its definition: the declaration the application publishes next to the metric, the documentation, and naming conventions like the `_total` suffix from the first lesson.
You'll see such a declaration in the next module, when the course gets to how metrics are exposed.

::remark-box
This split can feel abstract right now. The next units make it concrete: you'll see where the type shapes how you define and read a metric, and where it quietly disappears from the data.
::

So the type is decided when the metric is defined, needed whenever the data is read,
and absent from the data itself.
