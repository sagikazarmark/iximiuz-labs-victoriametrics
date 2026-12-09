---
kind: unit

title: Labels

name: labels
---

Let's start with a question again.

Suppose you want to make sure you never run out of milk.
Lattes use most of it, so what you need to know is:

**How many lattes do we sell in a day?**

Here is the data you have:

| Time | `coffees_sold_total` |
|---|---:|
| 09:00 | 3 |
| 10:00 | 32 |
| 11:00 | 35 |

35 coffees sold by 11:00. How many of those were lattes?

**You can't tell.** 🤷

Every order was folded into the same count, and the drink on the ticket went with it.

Most of the time, the total is all you need.
But some questions need a finer answer: not how many coffees, but how many of each kind.

Metrics don't keep the details of individual events, that's what makes them cheap.
What they _can_ keep is a **category** the event belongs to.
In our case, every sale (event) is a _latte_, an _espresso_, a _cappuccino_, or an _americano_.
The sale still disappears into a count, what survives is **which** count it went into.

::remark-box
This is a good trade.

A category has a handful of values, so it turns one count into a handful of counts:
still cheap to keep, and they still add up to the total.
::

**Labels** are how a metric records a category.

A **label** is a key-value pair attached to a metric.
In our case:

- `drink` is the **label name**
- `latte` is the **label value**

::image-box
---
:src: __static__/label.svg?v={{ now | unixEpoch }}
:alt: 'A label is a key-value pair attached to a metric'
---
::

Now you can keep one metric name for all four drinks:

| Time | Metric name | Label | Value |
|---|---|---|---:|
| 11:00 | `coffees_sold_total` | `drink="latte"` | 15 |
| 11:00 | `coffees_sold_total` | `drink="espresso"` | 10 |
| 11:00 | `coffees_sold_total` | `drink="cappuccino"` | 7 |
| 11:00 | `coffees_sold_total` | `drink="americano"` | 3 |

Only the label value differs between the rows, and the four values still add up to the total:

**15 + 10 + 7 + 3 = 35**

::details-box
---
:summary: Why not lattes_sold_total?
---

Four separate metrics (`lattes_sold_total`, `espressos_sold_total`, and so on) would also work,
but nothing would tie them together.

Getting the total back means knowing every name and adding them up by hand.

Labels keep the drinks apart _and_ together: you can look at one, or add them all up.
::

A sample can carry more than one label (or none at all).
Say the shop also records the roast of the beans, light or dark: that's a second label, `roast`, on every sale.
All the labels on one sample form its **label set**.

A **labeled sample** has four parts:

- the three from the previous lesson (timestamp, metric name, and value),
- the label set.

::image-box
---
:src: __static__/labeled-sample.svg?v={{ now | unixEpoch }}
:alt: 'A labeled sample contains a timestamp, the metric name, a label set, and a value.'
---
::

### See It in the Cafe

Start the playground for this lesson (if you haven't already).

It's the same cafe as before, with one difference: the notebook now keeps track of which drink each sale was.

Sell two lattes, one espresso, and one cappuccino.

::simple-task
---
:tasks: tasks
:name: verify_label_series
---
#active
Sell two lattes, one espresso, and one cappuccino in Observable Cafe.

#completed
The cafe has recorded the latte, espresso, and cappuccino sales.
::

Click **Observe now**.

The new entry shows the total (`Coffees sold: 4`) and, right below it, the breakdown: two lattes, one espresso, one cappuccino.
