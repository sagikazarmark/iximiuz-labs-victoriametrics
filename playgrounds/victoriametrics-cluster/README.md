::remark-box
💡 For use cases that don't require clustering, check out the [single-node playground](https://labs.iximiuz.com/playgrounds/{% nameOf "playground" "victoriametrics" %}).
::

## 🔧 System Components

| Machine | Component | Port | Purpose |
|---------|-----------|------|---------|
| gateway | **vminsert** | 8480 | Accepts incoming metrics and distributes them across storage nodes |
| gateway | **vmselect** | 8481 | Queries data from storage nodes and merges results |
| gateway | **vmagent** | 8429 | Scrapes metrics from cluster components and writes to vminsert |
| storage-01, storage-02 | **vmstorage** | 8482 | Stores time-series data on disk |

::image-box
---
:src: __static__/vmcluster.svg?v=@data.assetVersion@
:alt: VictoriaMetrics cluster components
---

VictoriaMetrics cluster components
::

## 🛠️ Tools

- `curl`: Used to interact with the VictoriaMetrics HTTP API directly

## 🎯 Getting Started

### Writing Metrics

From the **dev-machine** terminal:

Write a metric through vminsert:

```bash
curl -d 'my_custom_metric{env="playground"} 42' \
  http://gateway:8480/insert/0/prometheus/api/v1/import/prometheus
```

### Querying Metrics

Query through vmselect:

```bash
curl -s 'http://gateway:8481/select/0/prometheus/api/v1/query?query=up' | jq
```

Query the custom metric written above:

```bash
curl -s 'http://gateway:8481/select/0/prometheus/api/v1/query?query=my_custom_metric' | jq
```

### Querying with vmui

Open the **vmui** tab to access VictoriaMetrics' built-in query interface.
It supports [MetricsQL](https://docs.victoriametrics.com/metricsql/) with autocompletion, query tracing, and a variety of visualization options.

### Checking Cluster Health

Check vmstorage status on storage nodes (from dev-machine):

```bash
curl -s http://storage-01:8482/metrics | grep vm_rows
curl -s http://storage-02:8482/metrics | grep vm_rows
```

Check vmagent scrape targets:

```bash
curl -s http://gateway:8429/targets
```

::remark-box
💡 You can check the scrape config in the playground at `/etc/vmagent/scrape.yaml`.
::

## 📚 Learn More

- [Cluster Overview](https://docs.victoriametrics.com/cluster-victoriametrics/)
- [MetricsQL Reference](https://docs.victoriametrics.com/metricsql/)
- [Documentation](https://docs.victoriametrics.com)

## 🧩 Related Content

### 🧪 Playgrounds

- [VictoriaMetrics](https://labs.iximiuz.com/playgrounds/{% nameOf "playground" "victoriametrics" %})

**Happy learning! 🚀**
