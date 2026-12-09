---
kind: unit

title: Cardinality

name: cardinality
---

**Cardinality** is the number of distinct time series for a particular metric.
If you know the possible values of each label, you can work out the ceiling:
**multiply the number of possible values of each label**.

You've already seen most of it in this lesson: one series with no labels, four with `drink`, eight with `drink` and `roast`.
Add a third label, `size`, with three values, and the eight become twenty-four:

| Label set | New label's values | Series |
|---|---|---:|
| (empty) | - | 1 |
| `drink` | latte, espresso, cappuccino, americano | 4 |
| `drink`, `roast` | dark, light | 8 |
| `drink`, `roast`, `size` | small, medium, large | 24 |

::image-box
---
:src: __static__/cardinality.svg?v={{ now | unixEpoch }}
:alt: 'Three columns of coffees_sold_total series. Four series labeled by drink fan out into eight series labeled by drink and roast, which fan out into twenty-four series labeled by drink, roast, and size'
---
::

**Twenty-four is the ceiling, not the headcount.**
The multiplication counts every combination of label values, but a series only comes into existence when the first sample with that exact label set is recorded.
Combinations that never happen never become series.

Say espresso comes in small only, lattes in medium and large, and cappuccino in medium only.
Only americano gets all three sizes. Ten of the twenty-four slots stay empty:

::image-box
---
:src: __static__/cardinality-actual.svg?v={{ now | unixEpoch }}
:alt: 'The same fan-out as above, but ten of the twenty-four slots in the last column are empty and marked "not on the menu": small latte, medium and large espresso, small and large cappuccino, for both roasts. The column header reads 24 possible, 14 series'
---
::

Label values often travel together like this, so the real count lands below the product.
The product is still the number to plan with: it's the worst case, and only a menu change moves it.

**So why does cardinality matter?**

The example above shows how quickly it grows: every new label multiplies the number of possible series.
The time series database inside a monitoring system can handle thousands of series without breaking a sweat,
but there's a common pitfall, one that every label in this lesson has quietly avoided so far.

Remember what makes querying metrics cheap:
every question starts by selecting the series it needs, and only their data gets loaded.
_"How many lattes?"_ picks the 4 latte series (2 roasts x 2 sizes) out of the 14 and never touches the rest.

Look at the labels you've used. All their values can be read off the menu:

| Label | Possible values | Count |
|---|---|---:|
| `drink` | latte, espresso, cappuccino, americano | 4 |
| `roast` | dark, light | 2 |
| `size` | small, medium, large | 3 |

Value sets like these are **bounded**: you can list every value in advance.
That's what makes the multiplication trustworthy.
It gives you a ceiling you know ahead of time, and the ceiling only moves when the menu does.

Now imagine recording the order number as a label.
Every order gets a new number, so every order creates a new series:

::image-box
---
:src: __static__/unbounded-order-id.svg?v={{ now | unixEpoch }}
:alt: 'Three coffees_sold_total series, each labeled with a drink and a unique order_id and holding a single sample of value 1, followed by a grayed-out card hinting at many more series'
---
::

The value set of `order_id` is **unbounded**: normal operation keeps producing values nobody has seen before.
There's no ceiling to calculate, the count just grows:
a quiet day adds hundreds of series, a busy month hundreds of thousands.

And the cheap lookup is gone:
`drink="latte"` now matches one series for every latte ever ordered.
Selecting a few series and skipping the rest was the whole trick, and high cardinality breaks exactly that.

Putting a per-event identifier in a label is a **cardinality trap**: series growth follows the events instead of a fixed set of categories.

**Labels are for categories that group many events, not for details that identify one.**

::remark-box
For now, it's enough to know what cardinality is and to recognize the trap.

Later in the course, you'll learn how to choose safe labels when instrumenting an application,
and how the monitoring system protects itself when an unsafe one slips through anyway.
::
