# VictoriaMetrics

_Simple & Reliable Monitoring for Everyone._

## Learning Materials for VictoriaMetrics and Observability

VictoriaMetrics is a high-performance time series database and monitoring solution. This page collects iximiuz Labs learning materials for VictoriaMetrics and observability: ready-to-run playgrounds, Kubernetes environments, and guided tutorials for practicing metrics collection, storage, querying, and operations.

Use it as your entrypoint when you want to:

- Learn about Observability
- Run VictoriaMetrics without preparing your own lab environment
- Query metrics with `vmui` and MetricsQL
- See how cluster mode splits ingestion, querying, and storage across `vminsert`, `vmselect`, and `vmstorage`
- Deploy VictoriaMetrics on Kubernetes with the VictoriaMetrics Operator

No need to assemble the whole monitoring stack before learning the core ideas. Start a playground, try the commands, break things safely, and reset when you want a clean slate.

## Observability 101

A hands-on introduction to observability through metrics. Students learn the telemetry vocabulary, then build a metrics-first monitoring practice with Prometheus-compatible data, VictoriaMetrics, vmagent, MetricsQL/PromQL, Grafana, vmalert, and Alertmanager.

::grid
---
items:
- content: courses.{% nameOf "course" "observability-101" %}
---
::

Start with this course to learn the basics of Observability. Or skip to the sections below to jump straight to a playground or tutorial.

## Start in a Playground

Playgrounds are open-ended environments. Use them when you want a running system and room to experiment.

::grid
---
items:
  - playground: playgrounds.{% nameOf "playground" "victoriametrics" %}
  - playground: playgrounds.{% nameOf "playground" "victoriametrics-cluster" %}
  - playground: playgrounds.{% nameOf "playground" "victoriametrics-kubernetes" %}
---
::

## Follow a Tutorial

Tutorials are guided paths with concrete tasks and verification checks. Start here if you want step-by-step instructions instead of a blank terminal.

::grid
---
items:
  - content: tutorials.{% nameOf "tutorial" "getting-started-kubernetes" %}
---
::

## Suggested Learning Path

1. Go through hands-on introduction to Observability via [Observability 101 course](/courses/{% nameOf "course" "observability-101" %}) to learn the basics.
1. Open the [single-node playground](/playgrounds/{% nameOf "playground" "victoriametrics" %}) to get familiar with VictoriaMetrics and `vmui`.
1. Use the [Kubernetes playground](/playgrounds/{% nameOf "playground" "victoriametrics-kubernetes" %}) to inspect the Operator and its custom resources.
1. Complete the tutorial above to deploy VictoriaMetrics on Kubernetes and verify that metrics are being collected.
1. Open the [cluster playground](/playgrounds/{% nameOf "playground" "victoriametrics-cluster" %}) to see how VictoriaMetrics scales ingestion, querying, and storage.

**Happy learning!**
