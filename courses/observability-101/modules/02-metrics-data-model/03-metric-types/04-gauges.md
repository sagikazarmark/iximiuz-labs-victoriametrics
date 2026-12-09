---
kind: unit

title: Gauges

name: gauges
---

A **gauge** represents a current value: the temperature in the room, the liters of milk in the fridge,
the number of customers waiting at the counter.

Each sample replaces the previous one. The value can go up, go down, or stay where it is.

You suspect the weather has a say in how much coffee gets sold, so you start writing down the temperature as well.
Here is the same hour as in the counters unit, this time from the thermometer by the window:

| Time | `indoor_temperature_celsius` | What happened since the preceding sample |
|---|---:|---|
| 10:45 | 20 | First sample |
| 11:00 | 24 | The sun reached the front window |
| 11:15 | 29 | The espresso machine ran non-stop through the rush |
| 11:30 | 22 | Somebody propped the door open |
| 11:45 | 23 | The door is closed again |

The drop from `29` to `22` looks a lot like the counter reset from the previous unit. It isn't one.

For a counter, a drop meant the count started over and the raw values stopped being comparable.
For a gauge, a drop is the measurement doing its job: the room got cooler.

| Calculation | Result | Verdict |
|---|---:|---|
| Latest sample | `23` | The current temperature |
| Last minus first: `23 - 20` | `3` | The room is warmer than at 10:45, rarely the question |
| Highest sample | `29` | The warmest the samples caught |
| Average of the samples: `(20 + 24 + 29 + 22 + 23) / 5` | `23.6` | Typical temperature over the hour |
| Sum of the samples | `118` | Meaningless |

Two things follow from how the `29` and the `23.6` were found:

- **A gauge keeps no history.** The thermometer knows the current temperature and nothing else. The notebook holds only what you wrote down when you looked up.
- **A spike can disappear between samples.** A counter carries intervening sales into the next observation unless it resets. A gauge carries only the current value.

::image-box
---
:src: __static__/gauge-sampling-gap.svg?v={{ now | unixEpoch }}
:alt: 'A hypothetical temperature curve passes through the five recorded samples: 20, 24, 29, 22, and 23 degrees. It peaks at 31 degrees at 11:20 between observations, then falls before 11:30. The highest recorded sample remains 29 degrees.'
---

A peak of 31°C between observations leaves the highest recorded sample at 29°C
::

More frequent samples catch more of the movement. Once again, nothing eliminates the gap.

Drops are real, so minima, maxima, and averages are all on the table.
Whether an operation answers anything still depends on the unit and the question:

| Operation | Meaningful? | Why |
|---|---|---|
| Average of equally spaced temperature samples | Yes | It summarizes the hour |
| Add 8 customers at the Central shop and 5 at the Riverside shop | Yes | 13 customers across both shops right now |
| Add 5 liters of milk in the fridge and 10 in the back room | Yes | Same unit, one inventory |
| Add 23 degrees inside and 15 degrees outside | No | `38` is valid arithmetic and not a temperature anyone measured |

::remark-box
In software, gauges are everywhere something has a current state: memory in use, open connections, items waiting in a queue, requests in flight.

Some are set from a fresh measurement, like the thermometer. Others move up and down as work starts and finishes, like a headcount at the door. Either way, the latest value is the state, and a drop is news rather than a reset.
::

Counters answer how much has happened. Gauges answer what is true now.
The next unit turns the two behaviors into a decision, then lets you watch both in the cafe.
