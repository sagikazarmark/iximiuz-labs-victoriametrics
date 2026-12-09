---
kind: unit

title: From Shop to Service

name: from-shop-to-service
---

The stocktake has plenty of relatives in a software system.

| | Coffee shop | Software system |
|---|---|---|
| **The short-lived producer** | The weekly stocktake | A nightly report job, a database backup, a CI pipeline, a serverless function |
| **What it measures** | Beans on the shelf | Rows exported, backup size, build duration, records processed |
| **When it can be reached** | For a second, once a week | For seconds or minutes, on a schedule or on demand |
| **The delivery path** | `cafe-stocktake` posts two lines to vmagent | The batch job posts its result to a collector on exit |
| **The freshness question** | Did Monday's count happen? | Did last night's backup run? |

The last row is where push bites in production.
A backup job that stopped running looks, in storage, exactly like a backup job that's fine: the last sample is there, the number is plausible.
"Last successful run was three days ago" is the alert that catches it, and it only exists if the job also pushes a heartbeat: the time it last succeeded.

Two more relatives, at the edges of the table:

- **Applications using OpenTelemetry SDKs** (OpenTelemetry's instrumentation libraries) push OTLP, the OpenTelemetry Protocol, to a collector on an interval. They're long-lived, so they could be scraped, and their instrumentation library chose push anyway. The collector they push to is typically scraped or remote-writes onward, so the rest of the pipeline looks the same.
- **A collector in a restricted network** is the branch-office case: pull locally, remote write outward. Every managed Kubernetes cluster shipping metrics to a central backend is this shape.

Whatever the workload, the table from the previous unit still decides the path.
