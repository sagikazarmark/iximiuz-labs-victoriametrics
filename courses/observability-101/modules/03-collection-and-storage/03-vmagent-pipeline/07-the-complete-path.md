---
kind: unit

title: The Complete Path

name: the-complete-path
---

One last experiment, with one sample, through every component you've opened in this module.

Start at the producer. Read the latte counter off the endpoint:

```bash
curl -s http://localhost:8080/metrics | grep 'drink="latte"'
```

```text
cafe_coffees_sold_total{drink="latte"} 4
```

Four: two from the first lesson, two from the outage.

Now sell one latte in the :tab{text='Cafe' id='http-port-cafe'} tab, and read it again:

```bash
curl -s http://localhost:8080/metrics | grep 'drink="latte"'
```

```text
cafe_coffees_sold_total{drink="latte"} 5
```

The event happened, and the producer's state changed. Nothing else in the pipeline knows yet.

Wait ten seconds, one scrape interval, then read the series from storage over the half minute around the sale:

```bash
curl -sG http://localhost:8428/api/v1/export \
  --data-urlencode 'match[]=cafe_coffees_sold_total{drink="latte",instance="localhost:8080"}' \
  --data-urlencode 'start=-30s'
```

```json
{"metric":{"__name__":"cafe_coffees_sold_total","job":"cafe","instance":"localhost:8080","drink":"latte"},"values":[4,4,5],"timestamps":[1791293126034,1791293136034,1791293146034]}
```

There it is: `4`, then `5`, and the scrape that saw it stamped `1791293146034`.

::simple-task
---
:tasks: tasks
:name: verify_complete_path
---
#active
Sell a latte in the Central cafe and wait for the new count to reach storage.

#completed
The sale is in VictoriaMetrics as a new sample.
::

### Every step, in order

| # | What happened | Where | Evidence |
|---|---|---|---|
| 1 | A customer bought a latte | Cafe | The :tab{text='Cafe' id='http-port-cafe'} tab |
| 2 | The counter went from 4 to 5 | Cafe, in memory | `curl :8080/metrics` |
| 3 | vmagent scraped the endpoint and parsed the line | vmagent | `lastScrape` in `:8429/api/v1/targets` |
| 4 | The sample got the scrape time and the labels `job="cafe"`, `instance="localhost:8080"` | vmagent | The `metric` and `timestamps` fields in the export |
| 5 | Policy stage: nothing configured, sample passed through | vmagent | (nothing to see, which is the point) |
| 6 | The sample joined a block and was sent by remote write | vmagent | `vmagent_remotewrite_pending_data_bytes` stays at `0` |
| 7 | VictoriaMetrics ingested it and wrote the sample to its series | VictoriaMetrics | Step 8 finds it there |
| 8 | Export found the series by its labels and returned the sample | VictoriaMetrics | The output above |

The event and the sample are not the same thing, and the table shows exactly where they part ways: at step 3.
The sale was a moment; the sample is the counter's state ten seconds later, stamped with the collector's clock, labeled with the collector's view of the world.
Had two lattes sold between scrapes, step 3 would have produced one sample reading `6`, and nothing in storage would say there were two events.

That's the trade metrics make, from the first module: aggregate, cheap, and blind to individual events. You've now watched it operate end to end.
