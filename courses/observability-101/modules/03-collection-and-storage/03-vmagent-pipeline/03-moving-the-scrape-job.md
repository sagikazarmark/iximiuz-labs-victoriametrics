---
kind: unit

title: Moving the Scrape Job

name: moving-the-scrape-job
---

vmagent is already running in this playground. It just has nothing to do yet:

```bash
cat /etc/vmagent/vmagent.yml
```

```yaml
# vmagent scrapes nothing until a job is added here.
scrape_configs: []
```

```bash
curl -s http://localhost:8429/api/v1/targets | jq '.data.activeTargets | length'
```

```text
0
```

No targets. VictoriaMetrics is still scraping both cafes, exactly as it did in the last lesson.

### How vmagent was started

The scrape file is one of the flags on vmagent's service:

```bash
systemctl cat vmagent | grep -E 'promscrape|remoteWrite'
```

```text
  -promscrape.config=/etc/vmagent/vmagent.yml \
  -remoteWrite.url=http://localhost:8428/api/v1/write \
  -remoteWrite.tmpDataPath=/var/lib/vmagent \
  -remoteWrite.queues=1 \
```

One flag for what to collect, one for where to send it, one for where to hold what can't be sent yet.
The fourth is a lab setting: it makes vmagent send through a single connection instead of several,
so the queue you'll watch later in this lesson fills visibly even with this little data.
The last three are the rest of this lesson. The first one is the job you're about to move.

### Move it

The scrape configuration format is the same for both, so moving the job is moving the file.
Copy VictoriaMetrics' job to vmagent, and empty VictoriaMetrics' list:

```bash
sudo cp /etc/victoriametrics/scrape.yml /etc/vmagent/vmagent.yml
echo 'scrape_configs: []' | sudo tee /etc/victoriametrics/scrape.yml
```

Neither process has noticed yet. Both read their scrape file at startup, and re-read it when asked to on `/-/reload`:

```bash
curl -X POST http://localhost:8428/-/reload
curl -X POST http://localhost:8429/-/reload
```

Wait ten seconds, then ask each of them for its targets:

```bash
curl -s http://localhost:8428/api/v1/targets | jq '.data.activeTargets | length'
curl -s http://localhost:8429/api/v1/targets | jq '.data.activeTargets[] | {labels, health}'
```

```text
0
```

```json
{
  "labels": {
    "instance": "localhost:8080",
    "job": "cafe"
  },
  "health": "up"
}
{
  "labels": {
    "instance": "localhost:8090",
    "job": "cafe"
  },
  "health": "up"
}
```

VictoriaMetrics has no targets left. vmagent has both cafes, with the same `job` and `instance` labels VictoriaMetrics gave them.

::simple-task
---
:tasks: tasks
:name: verify_scrape_moved
---
#active
Move the `cafe` job from VictoriaMetrics to vmagent, and reload both.

#completed
vmagent scrapes both cafes, and VictoriaMetrics scrapes nothing.
::

### The series didn't notice

Read the Central cafe's inside temperature over the last minute:

```bash
curl -sG http://localhost:8428/api/v1/export \
  --data-urlencode 'match[]=cafe_inside_temperature_celsius{instance="localhost:8080"}' \
  --data-urlencode 'start=-1m'
```

```json
{"metric":{"__name__":"cafe_inside_temperature_celsius","job":"cafe","instance":"localhost:8080"},"values":[23,23,21,20,null,21,22],"timestamps":[1791292996034,1791293006034,1791293016034,1791293026034,1791293029381,1791293036034,1791293046034]}
```

One series, before and after. The first four samples were taken by VictoriaMetrics, the last two by vmagent, and storage can't tell them apart.
A series is identified by its metric name and labels. The `job` and `instance` labels come from the scrape configuration. And the configuration moved unchanged.

The `null` in the middle is the staleness marker from the scraping lesson.
When you reloaded VictoriaMetrics with an empty scrape file, it stopped scraping the cafe and marked the cafe's series stale. vmagent's first scrape landed on the next tick of the same ten-second rhythm.

So the samples are still arriving in VictoriaMetrics. vmagent scraped them; something carried them across.
That's the next unit.
