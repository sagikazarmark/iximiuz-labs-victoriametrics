---
kind: unit

title: Your First Scrape Job

name: your-first-scrape-job
---

::remark-box
VictoriaMetrics is already installed and running in the playground.
::

This lesson starts a fresh playground with two lattes and one espresso already sold,
whatever you clicked in the previous lesson. We'll collect those counts automatically.

A collector needs a list of endpoints to fetch, and VictoriaMetrics reads its list from a file:

```bash
cat /etc/victoriametrics/scrape.yml
```

```yaml
# VictoriaMetrics scrapes nothing until a job is added here.
scrape_configs: []
```

An empty list. Open the file in an editor:

```bash
sudoedit /etc/victoriametrics/scrape.yml
```

Replace the file's contents with one entry for the cafe,
the one in the :tab{text='Cafe' id='http-port-cafe'} tab:

```yaml [/etc/victoriametrics/scrape.yml]
global:
  scrape_interval: 10s

scrape_configs:
  - job_name: cafe
    static_configs:
      - targets:
          - localhost:8080
```

This is the Prometheus scrape configuration format, which most collectors read unchanged.
Eight lines, four ideas:

| Key | Meaning |
|---|---|
| `global.scrape_interval` | How often to fetch each endpoint, unless a job sets its own |
| `scrape_configs` | A list of jobs |
| `job_name` | The name of this group of endpoints |
| `static_configs.targets` | The endpoints to fetch, written down by hand: address and port |

Everything else is defaulted. The scheme is `http` and the path is `/metrics`, which is exactly where the cafe serves its metrics.

::details-box
---
:summary: How does VictoriaMetrics find this file?
---

VictoriaMetrics reads the file at startup, through one flag on its service:

```bash
systemctl cat victoriametrics | grep promscrape
```

```text
  -promscrape.config=/etc/victoriametrics/scrape.yml \
```
::

It's already running, so tell it to read the file again:

```bash
curl -X POST http://localhost:8428/-/reload
```

An empty reply only means VictoriaMetrics got the request.
If the file has a typo, the error goes to its log and the old list stays in place,
so let the check below confirm that the new list is live.
From then on, VictoriaMetrics fetches the cafe's endpoint every ten seconds and keeps every sample.

::simple-task
---
:tasks: tasks
:name: verify_first_scrape_job
---
#active
Add the cafe to the scrape configuration and reload VictoriaMetrics.

#completed
VictoriaMetrics is scraping the cafe.
::

The collector is running on its own now. Next, read back what it kept.
