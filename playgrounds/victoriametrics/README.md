::remark-box
💡 To explore VictoriaMetrics cluster mode, check out the [multi-node playground](https://labs.iximiuz.com/playgrounds/{% nameOf "playground" "victoriametrics-cluster" %}).
::

## 🔧 System Components

- **VictoriaMetrics**: Time-series database: stores and queries metrics

## 🛠️ Tools

- `curl`: Used to interact with the VictoriaMetrics HTTP API directly

## 🎯 Getting Started

### Writing Metrics

Write a metric using Prometheus text exposition format:

```bash
curl -d 'my_custom_metric{env="playground"} 42' http://localhost:8428/api/v1/import/prometheus
```

Write multiple metrics at once:

```bash
curl -d @- http://localhost:8428/api/v1/import/prometheus <<EOF
http_requests_total{method="GET",path="/"} 100
http_requests_total{method="POST",path="/api"} 25
EOF
```

### Querying Metrics

Instant query:

```bash
curl -s "http://localhost:8428/api/v1/query?query=vm_app_uptime_seconds" | jq
```

Range query (last 2 minutes):

```bash
curl -s "http://localhost:8428/api/v1/query_range?query=vm_app_uptime_seconds&start=$(date -d '2 minutes ago' +%s)&end=$(date +%s)&step=15s" | jq
```

Query the custom metric written above:

```bash
curl -s 'http://localhost:8428/api/v1/query?query=my_custom_metric' | jq
```

### Querying with vmui

Open the **vmui** tab to access VictoriaMetrics' built-in query interface.
It supports [MetricsQL](https://docs.victoriametrics.com/metricsql/) with autocompletion, query tracing, and a variety of visualization options.

### Checking Service Status

```bash
systemctl status victoriametrics
```

## 📚 Learn More

- [MetricsQL Reference](https://docs.victoriametrics.com/metricsql/)
- [Quick Start](https://docs.victoriametrics.com/quick-start/)
- [Single-node installation](https://docs.victoriametrics.com/victoriametrics/single-server-victoriametrics/)
- [Documentation](https://docs.victoriametrics.com)

## 🧩 Related Content

### 🧪 Playgrounds

- [VictoriaMetrics Cluster](https://labs.iximiuz.com/playgrounds/{% nameOf "playground" "victoriametrics-cluster" %})

**Happy learning! 🚀**
