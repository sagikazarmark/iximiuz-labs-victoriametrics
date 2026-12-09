---
kind: unit

title: Remote Write

name: remote-write
---

vmagent keeps nothing it scrapes. It sends every sample on to VictoriaMetrics, which is why the export at the end of the last unit kept working.
That's a new hop in the pipeline: vmagent opens a connection to VictoriaMetrics and hands the samples over.

Here are the flags that set it up, from vmagent's service definition:

```bash
systemctl cat vmagent | grep remoteWrite
```

```text
  -remoteWrite.url=http://localhost:8428/api/v1/write \
  -remoteWrite.tmpDataPath=/var/lib/vmagent \
  -remoteWrite.queues=1 \
```

One URL. Every sample vmagent has goes there.
The other two lines decide what happens when that URL doesn't answer, and the next unit takes them apart.

### The protocol

The format on this hop is **Prometheus remote write**: samples, batched, compressed, and POSTed to the receiver's `/api/v1/write`.
Prometheus defined it so that a Prometheus server could ship its samples to long-term storage;
today it's the common language between anything that collects Prometheus-style metrics and anything that stores them.
VictoriaMetrics receives it; vmagent sends it; so do Prometheus itself, the OpenTelemetry Collector, and most agents you'll meet.

::remark-box
Between vmagent and VictoriaMetrics, the two negotiate a more compact variant of the protocol automatically.
Nothing in this course depends on the difference. If you ever point vmagent at a receiver that only speaks the standard version, it falls back to it on its own.
::

Two things remote write is not:

- **Not an instrumentation protocol.** Applications don't speak remote write. The cafe exposes text; something else turns it into remote write.
- **Not a query protocol.** Data goes in through it; nothing comes out. Reading is a separate API, the export you've been using and the query APIs of the next module.

Notice who starts the exchange. On the scrape hop, the collector opens the connection to the producer: that's pull.
On this hop, the sender opens the connection to the receiver: that's **push**.
The last lesson of the module comes back to that distinction, with a producer that has to push for itself.
