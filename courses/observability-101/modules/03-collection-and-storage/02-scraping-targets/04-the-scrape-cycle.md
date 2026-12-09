---
kind: unit

title: The Scrape Cycle

name: the-scrape-cycle
---

The cafe and the collector run on two different clocks.

The cafe updates its counters the instant something happens: a sale lands, the count goes up.
The collector doesn't hear about the sale. It comes by every ten seconds, reads the snapshot, and leaves.

That's the **scrape cycle**: continuous updates on one side, periodic observations on the other.
It's the same relationship as the register and the notebook, with the person replaced by a schedule.

Notice who starts every exchange: the collector. It goes to the cafe and asks; the cafe only answers.
That's **pull** collection.

### Ten sales between scrapes

So far the cafe has sold exactly one espresso, the one from the last lesson.

Before selling more, make a prediction: if ten sales fit between two scrapes,
will storage receive ten new samples or one sample with a larger count?

Try it. In the :tab{text='Cafe' id='http-port-cafe'} tab, sell ten espressos as fast as you can click, then wait fifteen seconds or so: one scrape interval, plus a moment for the sample to become readable.

::simple-task
---
:tasks: tasks
:name: verify_espresso_burst
---
#active
Sell ten espressos in the cafe and wait for the next scrape.

#completed
VictoriaMetrics has a sample with all ten new espressos in it.
::

Then export the espresso series over the last minute:

```bash
curl -sG http://localhost:8428/api/v1/export \
  --data-urlencode 'match[]=cafe_coffees_sold_total{drink="espresso"}' \
  --data-urlencode 'start=-1m' | jq
```

::details-box
---
:summary: Example export response
---

```json
{
  "metric": {
    "__name__": "cafe_coffees_sold_total",
    "job": "cafe",
    "instance": "localhost:8080",
    "drink": "espresso"
  },
  "values": [
    1,
    1,
    1,
    1,
    1,
    11
  ],
  "timestamps": [
    1789944370366,
    1789944380366,
    1789944390366,
    1789944400366,
    1789944410366,
    1789944420366
  ]
}
```
::

In this example, six samples are ten seconds apart. Five of them say `1`. The last one says `11`.
Compare the values and timestamps in your response with your prediction.

Ten sales happened between two scrapes, and the collector saw none of them happen.
It saw the counter afterward, and the counter had done its job:
a running total forgives a missed observation, so the next sample carries all ten.
Had you been clicking for two minutes, the samples would show the total climbing in steps,
and the steps would be the sales between scrapes.

::image-box
---
:src: __static__/scrape-cycle.svg?v={{ now | unixEpoch }}
:alt: 'Ten sales land between two scrapes; the samples read 1, 1, 1, 1, 1, then 11'
---

The collector sees the counter, never the sales
::

Two things to keep apart from now on:

| | Happens | Who decides when |
|---|---|---|
| **An event** | A sale, a request, a thermometer moving | The world |
| **A scrape** | One fetch of the snapshot | The collector's schedule |

A scrape never collects events. It collects the state the events left behind.
