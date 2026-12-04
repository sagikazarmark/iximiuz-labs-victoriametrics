This playground runs [Observable Cafe](https://github.com/sagikazarmark/observable-cafe), an interactive example for exploring how applications expose metrics.

The cafe and its `/metrics` endpoint are already running as a systemd service.

TEST CONTENT

## System Components

| Component | Port | Purpose |
| --- | ---: | --- |
| Observable Cafe | 8080 | Serves the interactive cafe and its Prometheus metrics |
| Caddy | 8081 | Cafe Admin tab: redirects to `/admin` and proxies the cafe |

## Getting Started

Open the **Cafe** tab and work through the three stages:

| Stage | What it shows |
| --- | --- |
| `/samples` | Observations capture samples, not everything that happens between them |
| `/labels` | Labels split one measurement into related time series |
| `/types` | Counters accumulate while gauges can rise and fall |

The cafe starts its accelerated clock when you open a stage. Sell a few drinks, wait for the next observation, and compare the notebook with the live metrics.

## Inspecting Metrics

Read the same scrape endpoint that a Prometheus-compatible collector would use:

```bash
curl http://localhost:8080/metrics
```

The endpoint exposes these metrics:

```text
cafe_coffees_sold_total{drink="..."}
cafe_inside_temperature_celsius
cafe_outside_temperature_celsius
```

## Checking the Service

Check the service status:

```bash
systemctl status observable-cafe
```

Follow its logs:

```bash
journalctl -u observable-cafe -f
```

## Learn More

- [Observable Cafe repository](https://github.com/sagikazarmark/observable-cafe)
- [Prometheus metric types](https://prometheus.io/docs/concepts/metric_types/)
- [Prometheus exposition formats](https://prometheus.io/docs/instrumenting/exposition_formats/)

**Happy learning! 🚀**
