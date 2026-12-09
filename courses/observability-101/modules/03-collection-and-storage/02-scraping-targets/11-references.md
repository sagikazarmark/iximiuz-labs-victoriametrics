---
kind: unit

title: References

name: references
---

💡 To learn more about the concepts covered in this lesson, check out the resources below.

- [Prometheus: jobs and instances](https://prometheus.io/docs/concepts/jobs_instances/): where the two labels come from and what they mean
- [Prometheus: scrape configuration](https://prometheus.io/docs/prometheus/latest/configuration/configuration/#scrape_config): every setting a scrape target can have, including interval, timeout, and metrics path
- [VictoriaMetrics: scraping Prometheus targets](https://docs.victoriametrics.com/victoriametrics/single-server-victoriametrics/#how-to-scrape-prometheus-exporters-such-as-node-exporter): `-promscrape.config`, and the same scraper vmagent uses
- [Export API](https://docs.victoriametrics.com/victoriametrics/url-examples/#apiv1export): every parameter `/api/v1/export` accepts
- [VictoriaMetrics: Prometheus staleness markers](https://docs.victoriametrics.com/victoriametrics/vmagent/#prometheus-staleness-markers): the `null` you saw when a series stopped
- [VictoriaMetrics: retention](https://docs.victoriametrics.com/victoriametrics/single-server-victoriametrics/#retention): `-retentionPeriod`, and how old samples get removed
- [Cardinality](https://docs.victoriametrics.com/victoriametrics/keyconcepts/#cardinality): active series, churn, and why the count matters to storage
- [Prometheus FAQ: why pull rather than push?](https://prometheus.io/docs/introduction/faq/#why-do-you-pull-rather-than-push)
- [Pull doesn't scale, or does it?](https://prometheus.io/blog/2016/07/23/pull-does-not-scale-or-does-it/): the 2016 Prometheus post on the trade-off
