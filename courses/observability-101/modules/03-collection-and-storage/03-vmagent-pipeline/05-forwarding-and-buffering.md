---
kind: unit

title: Forwarding and Buffering

name: forwarding-and-buffering
---

The last stage is the one that crosses a network to a different process. It's also the one that fails most often, so it's the one with the most machinery behind it.

vmagent doesn't send samples one at a time. It collects them into **blocks**, and every second or so, or sooner when a block fills up,
it POSTs the block to the remote-write URL. VictoriaMetrics answers `204`, and the block is forgotten.

When VictoriaMetrics doesn't answer, the block isn't forgotten. It waits.

### Break the hop

Before stopping storage, predict what will happen to `up` for the cafes.
Will it drop to `0`? Which connection does it describe?

Stop the database:

```bash
sudo systemctl stop victoriametrics
```

Nothing upstream notices. Sell two lattes in the :tab{text='Cafe' id='http-port-cafe'} tab; the sales go through, because the cafe and vmagent are fine.
Then check what vmagent reports about its output side:

```bash
curl -s http://localhost:8429/metrics | grep vmagent_remotewrite_pending_data_bytes
```

```text
vmagent_remotewrite_pending_data_bytes{path="/var/lib/vmagent/persistent-queue/1_FF9C8EEDCB08798A", url="1:secret-url"} 466
```

Run it again every ten seconds or so, and it climbs a scrape's worth of samples at a time:

| Seconds since the stop | Pending bytes |
|---:|---:|
| 10 | 466 |
| 20 | 1,373 |
| 30 | 2,271 |
| 40 | 3,168 |
| 50 | 4,074 |

Those bytes are waiting in vmagent's **persistent queue**.
When a block can't be sent, vmagent writes it to the queue on disk and keeps collecting.
If vmagent itself restarted now, the queue would still be there, because it's on disk.

::details-box
---
:summary: Queue labels and retry logs
---

The `path` label names the queue directory under `-remoteWrite.tmpDataPath`.
The `url` label is masked on purpose: `1:secret-url` means the first `-remoteWrite.url`, hidden because real URLs often carry credentials.

To inspect the retries:

```bash
sudo journalctl -u vmagent --since -1m | grep -o "couldn't send.*" | tail -2
```

```text
couldn't send a block with size 110 bytes to "1:secret-url": Post "http://localhost:8428/api/v1/write": dial tcp4 127.0.0.1:8428: connect: connection refused; try -enableTCP6 command-line flag for dialing ipv6 addresses; re-sending the block in 8.670 seconds. (Similar 0 log messages were dropped due to throttling)
couldn't send a block with size 110 bytes to "1:secret-url": Post "http://localhost:8428/api/v1/write": dial tcp4 127.0.0.1:8428: connect: connection refused; try -enableTCP6 command-line flag for dialing ipv6 addresses; re-sending the block in 17.340 seconds. (Similar 0 log messages were dropped due to throttling)
```

`connection refused`, then a retry. Each failure doubles the wait, up to a minute, so the delays in your log depend on how long the database has been down.
The queued blocks wait for another attempt.
::

::image-box
---
:src: __static__/queue-during-outage.svg?v={{ now | unixEpoch }}
:alt: 'While VictoriaMetrics is stopped, scrapes continue every ten seconds, the queue grows from 466 to 4,074 bytes, and remote write fails with connection refused, retrying after 8.7 and then 17.3 seconds; after the restart one send succeeds and the queue drains to 0'
---

Scrapes keep going, the queue grows, and the retries back off until the database is back
::

### Recover

Start the database again:

```bash
sudo systemctl start victoriametrics
```

vmagent sends again at its next retry, which can be up to a minute away. Then:

```bash
curl -s http://localhost:8429/metrics | grep vmagent_remotewrite_pending_data_bytes
```

```text
vmagent_remotewrite_pending_data_bytes{path="/var/lib/vmagent/persistent-queue/1_FF9C8EEDCB08798A", url="1:secret-url"} 0
```

The queue drained. Now read a series that was scraped during the outage:

```bash
curl -sG http://localhost:8428/api/v1/export \
  --data-urlencode 'match[]=up{instance="localhost:8080"}' \
  --data-urlencode 'start=-2m'
```

::details-box
---
:summary: Example export response after recovery
---

```json
{"metric":{"__name__":"up","job":"cafe","instance":"localhost:8080"},"values":[1,1,1,1,1,1,1,1,1,1,1,1],"timestamps":[1789945130366,1789945140366,1789945150366,1789945160366,1789945170366,1789945180366,1789945190366,1789945200366,1789945210366,1789945220366,1789945230366,1789945240366]}
```
::

In this example, twelve samples are ten seconds apart, with no gap. The database was down for fifty of those seconds and the record doesn't show it,
because the samples carry the time they were scraped, not the time they finally arrived.
Your sample count depends on how long you kept storage down. Look for ten-second spacing through the outage.
(If you moved the scrape job less than two minutes ago, the window also catches the `null` from the hand-over.)

What about your prediction? Every scrape reads `1`.
`up` watches the hop from vmagent to the cafes, and that hop was fine.
The growing queue showed the break downstream of the collector. Different hop, different signal.

Had VictoriaMetrics still been doing its own scraping, as in the last lesson, those fifty seconds would never have been sampled at all.
With a separate collector and room in its queue, this outage delayed delivery without losing samples.

::image-box
---
:src: __static__/outage-cost.svg?v={{ now | unixEpoch }}
:alt: 'The up series for the Central cafe across a fifty-second database outage: when VictoriaMetrics scrapes for itself, the samples in the outage are never taken; with vmagent in front, every sample is there, delivered after the restart'
---

The same outage, with and without a separate collector
::

::simple-task
---
:tasks: tasks
:name: verify_queue_drained
---
#active
Stop VictoriaMetrics, let vmagent queue some samples, then start it again and wait for the queue to drain.

#completed
VictoriaMetrics is back and vmagent's queue is empty.
::

### A queue is not storage

It's tempting to read the last experiment as "vmagent stores data too." It doesn't, and the difference is worth stating plainly:

| | vmagent's queue | VictoriaMetrics |
|---|---|---|
| **Holds samples** | Until storage acknowledges them | For the retention period |
| **Can be queried** | No | Yes |
| **Size** | Grows with the outage, until the disk is full or a limit stops it | Grows with series, frequency, and retention |

The queue buys time. How much depends on disk and on how fast samples arrive, and by default there is no limit until the disk runs out.
What it never buys is a way to read the data. For that, the samples have to reach VictoriaMetrics.
