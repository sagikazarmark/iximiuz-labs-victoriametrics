---
kind: unit

title: Samples Over Time

name: samples-over-time
---

To spot a trend, you need to see how a metric **changes** over time, and for that you need more than one sample.
How many samples you have matters less than **how often** you collect them.

The time between two observations is your call.
It depends on what you want to find out:

- The busiest day of the week: one sample at the end of each day
- Rush hours: one sample at the end of each hour

::remark-box
Different monitoring systems have different names for this.
Prometheus and VictoriaMetrics call it the **scrape interval** when they collect samples by periodically asking (_scraping_) the application, much like you check the register.
OpenTelemetry calls it the **export interval**.

Whatever the name, it sets the **resolution** of your data: how often a sample is taken.
Sample every hour and you'll see the lunch rush, sample once a day and you won't.
More on that later.
::

Let's say you recorded a sample every hour:

| Time | `coffees_sold_total` | Change from previous sample |
|---|---:|---:|
| 08:00 | 0 | - |
| 09:00 | 3 | +3 |
| 10:00 | 32 | +29 |
| 11:00 | 35 | +3 |
| 12:00 | 40 | +5 |
| 13:00 | 90 | +50 |
| 14:00 | 120 | +30 |
| 15:00 | 130 | +10 |
| 16:00 | 131 | +1 |
| 17:00 | 131 | +0 |

The last column is where the trends show up:

- Early morning: a slow start
- Around 10:00: a small morning peak
- Late morning: quiet
- Lunch: the rush hour
- After 15:00: almost nothing

One day isn't enough to draw conclusions.
But if the same pattern shows up day after day, you can act on it.

For example: nobody bought anything after 16:00, so you could close an hour earlier.

Or open an hour later and get an extra hour of sleep. 😉
