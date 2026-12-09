---
kind: unit

title: Did the Scrape Work?

name: did-the-scrape-work
---

A scrape can fail. The target can be down, slow, or answering with an error.
The cafe can't reliably report a failed scrape: the collector's request may never reach it, or the collector may never receive its response.
Only the collector knows, so the collector writes it down, as a metric of its own: **`up`**.

```bash
curl -sG http://localhost:8428/api/v1/export \
  --data-urlencode 'match[]=up' \
  --data-urlencode 'start=-1m' | jq
```

```json
{
  "metric": {
    "__name__": "up",
    "job": "cafe",
    "instance": "localhost:8090"
  },
  "values": [
    1,
    1,
    1,
    1,
    1,
    1
  ],
  "timestamps": [
    1791502301222,
    1791502311222,
    1791502321222,
    1791502331222,
    1791502341222,
    1791502351222
  ]
}
{
  "metric": {
    "__name__": "up",
    "job": "cafe",
    "instance": "localhost:8080"
  },
  "values": [
    1,
    1,
    1,
    1,
    1,
    1
  ],
  "timestamps": [
    1791502296034,
    1791502306034,
    1791502316034,
    1791502326034,
    1791502336034,
    1791502346034
  ]
}
```

One series per target, one sample per scrape, with the same `job` and `instance` labels as the target's own samples.
`1` means the scrape succeeded, `0` means it failed. Six scrapes each, six successes each.

Because the collector knows who it should be hearing from, it can say who it didn't hear from.

`up` has a few siblings, written the same way, once per scrape. Two are worth knowing by name:

- `scrape_duration_seconds`: how long the scrape took
- `scrape_samples_scraped`: how many samples the response contained

Every Prometheus-compatible collector writes them. Next lesson, a different collector does the scraping, and you'll find the same three there.

### `up` is not application health

`up` is the most-watched metric in most monitoring setups, and the most misread.

`up=1` means one thing: **the collector reached the endpoint and got a successful answer.** It doesn't say anything about the application behind it.

| Situation | `up` |
|---|---|
| The cafe hasn't sold a coffee in an hour | `1` |
| The espresso machine is broken and every order fails | `1` |
| The cafe is on fire, but the process is still answering `/metrics` | `1` |
| Someone stopped the cafe process | `0` |
| The network between collector and cafe is down | `0` |
| The cafe is so overloaded that `/metrics` takes longer than the timeout | `0` |
| The cafe answers with a `500` | `0` |

The first three are application problems, and `up` is blind to them: the evidence for those lives in the cafe's own metrics.
The last four are collection problems, and `up` is exactly the right signal.

Keep the two apart: **`up` tells you whether the collector got through to the target**, not whether the target is doing its job.
