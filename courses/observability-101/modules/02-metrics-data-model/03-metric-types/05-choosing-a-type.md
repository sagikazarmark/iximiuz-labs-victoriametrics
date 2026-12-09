---
kind: unit

title: Choosing a Type

name: choosing-a-type
---

The right type comes from the question you will ask later, not from the measurement in front of you now.

Use this sequence:

1. **Are you counting events that accumulate?** Use a counter. Ask how much the count changed over a period (the difference between the samples at its two ends), or how fast it changed (that difference divided by the length of the period). The raw lifetime total alone rarely answers anything.
2. **Are you measuring current state?** Use a gauge. Decide whether the question needs the latest value, the highest or lowest sample, the average, or a sum, and whether the unit allows it.
3. **Neither?** Some measurements fit neither behavior. How long each order took is the shop's example: no running total or latest value tells you how long orders usually take or how slow the slow ones are. What you want to know is **how the durations spread out**, and that needs a type of its own.

::remark-box
A different metric type exists for exactly this.
We will explain it later in the course, where more practical examples make it easier to see how it works.
::

The shop's measurements now have clear semantics:

| Future question | Measurement | Type | Valid thinking |
|---|---|---|---|
| How many lattes were sold in the last hour? | `coffees_sold_total` with `drink="latte"` | Counter | Reset-aware increase over the hour |
| How many customers are inside now? | `customers_in_shop` | Gauge | Latest value; sum across shops when useful |
| How much milk remains? | `milk_liters` | Gauge | Latest value; sum compatible inventories |
| How warm was the room today? | `indoor_temperature_celsius` | Gauge | Min, max, or average over suitable samples |
| How long do orders usually take, and how slow are the slow ones? | `coffee_order_duration_seconds` | Neither | Will be covered later in the course |

### Watch Both Types Move

Start the playground for this lesson (if you haven't already), then open the :tab{text='Cafe' id='http-port-cafe'} tab.

Three things changed since the last lesson:

- Observations are automatic now, every seven minutes of cafe time. One real second is one cafe minute, so that's every seven seconds for you.
- A second thermometer hangs outside the door, so every entry records the outside temperature next to the inside one.
- The notebook gained a **Metrics** view: the same entries sorted by metric, each one named as a counter or a gauge.

Before you start, predict two things:

- If you stop selling coffees, will the next entry still contain a coffee count? What value will it have?
- Can a thermometer change without that change appearing in the notebook?

Sell a few coffees. Wait for an entry to appear. Sell a few more, and wait again.
Keep going until the notebook holds at least five entries.
Leave one interval without sales so you can check your first prediction too.

::simple-task
---
:tasks: tasks
:name: verify_counter_and_gauge_entries
---
#active
Collect at least five notebook entries over at least twenty minutes of cafe time, with coffees sold between at least two of them.

#completed
The notebook shows a counter that only climbed and two gauges that moved both ways.
::

Now open **Metrics** and compare the cards with your predictions:

- **Coffees sold** is a counter. It climbed each time you sold something and never came back down. An entry with no sales since the previous one records the same count again. What you sold between two entries shows up as the difference between them, and nothing else about those sales survives.
- **Inside temperature** and **Outside temperature** are gauges. Each card shows the latest sample and a chart of what was written down. The chart goes both ways, and no drop on it is a reset.

Watch the thermometers on the left for a while.
They move between entries, and a move that reverses before the next entry never reaches the chart.
That's the gap from the gauges unit, live.
