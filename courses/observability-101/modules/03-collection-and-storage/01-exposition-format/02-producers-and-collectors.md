---
kind: unit

title: Producers and Collectors

name: producers-and-collectors
---

Look at what actually happens when a line goes into the notebook.

1. The register keeps a running count of coffees sold, and the thermometers show the current temperature. Nobody asks them to; they keep their numbers up to date on their own.
2. Every fifteen minutes, you walk up to them and read the numbers.
3. You check the clock and write the time next to the readings.
4. The line goes into the notebook, where it waits until someone needs the information.

Two roles are hiding in those steps:

| Role | In the shop | In a software system | Job |
|---|---|---|---|
| **Producer** | The register and the thermometers | The application | Measure, keep the current value up to date, show it to whoever looks |
| **Collector** | You | Whoever counts the access log lines | Read the current values on a schedule, stamp them with the time, keep them for later |

::image-box
---
:src: __static__/collection-sides.svg?v={{ now | unixEpoch }}
:alt: 'A collector asks the cafe and a web service for their current values, gets each metric name with its value, and adds an 11:00 sample to the time series of that metric'
---

The producer reports only current values; the time comes from the collector's clock
::

The producer never deals with time or history. For each measurement, it knows one thing: the value right now.
Everything that turns those values into samples (the schedule, the timestamp, the notebook) is the collector's doing.

That's where the problem sits. The producer side works fine: the register never gets tired of counting. **The collector side is you.**
