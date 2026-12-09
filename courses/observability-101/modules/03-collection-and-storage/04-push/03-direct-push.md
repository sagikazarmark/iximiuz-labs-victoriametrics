---
kind: unit

title: Direct Push

name: direct-push
---

vmagent has an **ingestion endpoint** for exactly this: a URL that accepts the Prometheus exposition format in the body of a POST.

```text
http://localhost:8429/api/v1/import/prometheus
```

Post a line there, and vmagent treats it the same way it treats a line it scraped.

The stocktake script does that. Here is the shelf it counts:

```bash
cat /etc/cafe/shelf
```

```text
light 1800
dark 2200
```

And here is the script doing its job:

```bash
cafe-stocktake
```

```text
Counted the shelf:
cafe_stocktake_beans_grams{roast="light"} 1800
cafe_stocktake_beans_grams{roast="dark"} 2200

Sending to http://localhost:8429/api/v1/import/prometheus
Done.
```

Two sample lines, in the exposition format from the first lesson, sent with one HTTP request.
Underneath, the script's push is a single `curl`, with the two lines as the body of a `POST`:

```bash
curl --data-binary 'cafe_stocktake_beans_grams{roast="light"} 1800
cafe_stocktake_beans_grams{roast="dark"} 2200' \
  http://localhost:8429/api/v1/import/prometheus
```

No need to run it yourself: every push adds a sample, so a second one would show up in everything you read next.

vmagent answers `204 No Content`: accepted, nothing to add. Then the script exits, and the producer is gone.

### Read it back

vmagent passes the lines on to storage within a few seconds. Give it a moment, then ask storage for the series:

```bash
curl -sG http://localhost:8428/api/v1/export \
  --data-urlencode 'match[]=cafe_stocktake_beans_grams' | jq
```

```json
{
  "metric": {
    "__name__": "cafe_stocktake_beans_grams",
    "roast": "dark"
  },
  "values": [
    2200
  ],
  "timestamps": [
    1791293315922
  ]
}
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

::simple-task
---
:tasks: tasks
:name: verify_stocktake_pushed
---
#active
Run `cafe-stocktake` and wait for the beans count to reach storage.

#completed
The stocktake's samples are in VictoriaMetrics.
::

Two series, one sample each. Compare them with a scraped series and two things stand out.

**The timestamp is the moment of arrival.** The line carried no timestamp, so the receiver stamped it, exactly as the collector stamps a scrape.
The same rule applies in both directions: whoever turns a line into a sample supplies the time, unless the line brought its own.

**There is no `job` and no `instance`.** Nobody added them.
vmagent labels what it scrapes with the target it scraped from; a pushed line has no target, so it gets exactly the labels the sender wrote and nothing else.
If the stocktake wanted a `shop="central"` label, it would have to put one on the line itself.

### Who owns delivery

In pull, the collector owns the schedule and the retries. If a scrape fails, vmagent tries again in ten seconds, and `up` records the gap.

In push, that responsibility moves to the sender.
Had vmagent been unreachable when the script ran, the `curl` would have failed, the script would have exited with an error, and the count would exist nowhere.
Nobody retries on the producer's behalf. The producer decides whether to try again, how many times, and what to do if it gives up.

That's the trade you make for not needing an endpoint: nobody has to reach the producer anymore, and in exchange it owns the retries and the decision to give up.
