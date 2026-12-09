---
kind: unit

title: Stale Values

name: stale-values
---

A delivery arrives: two kilos of light roast. Open the shelf file:

```bash
sudoedit /etc/cafe/shelf
```

Change the light roast to 3800:

```text [/etc/cafe/shelf]{1}
light 3800
dark 2200
```

Don't run the stocktake yet. Predict what storage will show after twenty seconds:
the new count, another sample of the old count, or the original sample unchanged?

Wait twenty seconds, two scrape intervals, then read the series again:

```bash
curl -sG http://localhost:8428/api/v1/export \
  --data-urlencode 'match[]=cafe_stocktake_beans_grams{roast="light"}' | jq
```

::details-box
---
:summary: Example export response before rerunning the stocktake
---

```json
{
  "metric": {
    "__name__": "cafe_stocktake_beans_grams",
    "roast": "light"
  },
  "values": [
    1800
  ],
  "timestamps": [
    1791293315922
  ]
}
```
::

Still `1800`. Same sample, same timestamp.

The shelf changed; nothing told storage. Unlike a scrape, waiting for another interval doesn't trigger a new observation here.

### Nothing says the producer is alive

That's the smaller problem. The bigger one is what you *can't* see.

Suppose the stocktake never sends another sample. What evidence would distinguish a failed job from one that simply hasn't run yet?

When you stopped the Riverside cafe, `up` dropped to `0` within ten seconds, the targets API said `connection refused`, and its series stopped.
The collector knew what it expected to hear from, so it could report what went quiet.

The stocktake has no target. No `up`, no `scrape_duration_seconds`, no entry in the targets API, nothing.
If the weekly cron entry breaks, or the script starts failing, the last value sits in storage looking perfectly healthy.
Nobody is expecting anything, so nobody notices the silence.

**A pushed sample proves that a push happened. It says nothing about whether another one ever will.**

### Freshness is the producer's job

The only clue you have is the timestamp. `1791293315922` is a moment; if it's a week and a day old, something is wrong.
"How old is the newest sample?" is a question you'll learn to ask storage in the next module, and to alert on later in the course.

Producers that push and care about being missed help in one of two ways:

- **Push on a schedule and check the schedule.** A stocktake every Monday means a sample every Monday; a missing Monday is the alarm.
- **Push a heartbeat.** A separate series that says "I ran at this time," even when the real measurement hasn't changed.

Either way, the evidence has to be designed in. Pull gives you liveness for free; push makes you build it.

### Rerun

Now run the stocktake again:

```bash
cafe-stocktake
```

```text
Counted the shelf:
cafe_stocktake_beans_grams{roast="light"} 3800
cafe_stocktake_beans_grams{roast="dark"} 2200

Sending to http://localhost:8429/api/v1/import/prometheus
Done.
```

```bash
curl -sG http://localhost:8428/api/v1/export \
  --data-urlencode 'match[]=cafe_stocktake_beans_grams{roast="light"}' | jq
```

::details-box
---
:summary: Example export response after rerunning the stocktake
---

```json
{
  "metric": {
    "__name__": "cafe_stocktake_beans_grams",
    "roast": "light"
  },
  "values": [
    1800,
    3800
  ],
  "timestamps": [
    1791293315922,
    1791293342096
  ]
}
```
::

Two samples now: `1800` at the original timestamp and `3800` at a new one. The delivery is on the record.

::image-box
---
:src: __static__/push-freshness.svg?v={{ now | unixEpoch }}
:alt: 'The first stocktake pushes a light-roast sample of 1800 grams. A delivery raises the shelf to 3800 grams, but twenty seconds of waiting creates no sample: storage still holds 1800 at its original timestamp. Rerunning the stocktake pushes 3800 with a new timestamp. Only the two push events create samples.'
---

The shelf changes on delivery. The stored series gains a sample only when the stocktake pushes again
::

::simple-task
---
:tasks: tasks
:name: verify_stocktake_rerun
---
#active
Record the delivery: update the shelf, run the stocktake again, and wait for the new count to reach storage.

#completed
Storage has the light roast count after the delivery.
::
