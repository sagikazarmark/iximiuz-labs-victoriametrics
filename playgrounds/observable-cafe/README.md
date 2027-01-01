This playground runs [Observable Cafe](https://github.com/sagikazarmark/observable-cafe), an interactive example for exploring how applications expose metrics.

The cafe and its `/metrics` endpoint are already running as a systemd service.

## System Components

| Component | Port | Purpose |
| --- | ---: | --- |
| Observable Cafe | 8080 | Serves the interactive cafe and its Prometheus metrics |
| Caddy | 8081 | Cafe Admin tab: redirects to `/admin` and proxies the cafe |

## Getting Started

Open the **Cafe** tab to start the accelerated clock. Sell a few drinks, wait for the next observation, and compare the notebook with the live metrics.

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

## Generating History

In the terminal, simulate a ten-hour shift without changing the running cafe:

```bash
observable-cafe generate --preset types --seed 42 \
  --start 2026-12-30T08:00:00Z --duration 10h --scrape-interval 10s \
  > cafe.prom
```

Each line ends with a Unix timestamp in milliseconds. Look up the latte counter at 10:30 UTC:

```bash
grep '^cafe_coffees_sold_total{drink="latte"} .* 1798626600000$' cafe.prom
```

You should see `59` lattes. Change `--start` to move the same sales and temperatures to a different day, or change `--seed` to simulate a different shift.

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
