---
kind: unit

title: 'Practice: Interpreting Metrics'

name: practice
---

Apply the same reasoning to an order-processing service. Try each exercise before opening its answer.

### Choose a type

For each measurement, choose a counter, a gauge, or neither on its own, and explain why:

- Completed orders since the process started, to find how many completed in the last hour.
- Orders currently waiting, to find the queue's size now.
- Individual order durations, to find how long orders usually take and how slow the slow ones are.

::details-box
---
:summary: Check your choices
---

- **Completed orders: counter.** Completions accumulate; a reset-aware increase answers the hourly question.
- **Waiting orders: gauge.** The current queue can grow or shrink; its latest value answers the question.
- **Order durations: neither on its own.** A running total or the latest duration doesn't describe the spread of durations.
::

### Read a counter across a reset

Here are four samples from the service's counter of completed orders:

| Time | Value |
|---|---:|
| 12:00 | 40 |
| 12:05 | 47 |
| 12:10 | 3 |
| 12:15 | 8 |

Between which samples did a reset occur? What minimum number of orders completed between 12:00 and 12:15?
Can you recover the exact total from these samples?

::details-box
---
:summary: Check your reasoning
---

The drop from `47` to `3` reveals a reset between 12:05 and 12:10.
The reset-aware increase is `(47 - 40) + 3 + (8 - 3) = 15`: at least 15 orders completed.

Any orders completed after the 12:05 sample but before the reset disappeared with the old count.
These samples can't tell you how many there were, so they don't establish the exact total.
::
