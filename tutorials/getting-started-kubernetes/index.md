VictoriaMetrics has a dedicated [Kubernetes Operator](https://docs.victoriametrics.com/operator/) that handles deploying and managing VictoriaMetrics components on Kubernetes,
as well as configuring scrape targets for your applications (and even for Kubernetes itself).

In this tutorial, you will learn how to:

- Install the VictoriaMetrics Operator
- Deploy a single-node VictoriaMetrics instance
- Deploy [vmagent](https://docs.victoriametrics.com/victoriametrics/vmagent/)
- Configure Kubernetes metrics scraping
- Query cluster metrics from the terminal

## Installing the Operator

The VictoriaMetrics Operator publishes ready-to-use Kubernetes manifests on its [GitHub releases page](https://github.com/VictoriaMetrics/operator/releases).

Set the version to install:

```bash
VM_OPERATOR_VERSION={{ .Extra.bake.VM_OPERATOR_VERSION }}
```

Apply the manifest to install the operator, its CRDs, and the required RBAC resources:

```bash
{{ readFileBlock "solution/solve.sh" "installOperator" }}
```

This creates the `vm` namespace and deploys the operator in it.

Wait for the operator to become ready:

```bash
{{ readFileBlock "solution/solve.sh" "waitOperator" }}
```

::simple-task
---
:tasks: tasks
:name: verify_operator_running
---
#active
Waiting for the operator to be installed...

#completed
Operator is up and running.
::

::remark-box
💡 The operator is also available as a Helm chart.
Check out the [documentation](https://docs.victoriametrics.com/helm/victoriametrics-operator/) for details.
::

## Deploying a Single-Node Instance

Now that the operator is running, take a look at the Custom Resource Definitions (CRDs) it installed:

```bash
{{ readFileBlock "solution/solve.sh" "listCrds" }}
```

Each CRD represents a different VictoriaMetrics component or configuration that the operator knows how to manage.
You'll use three of them in this tutorial:

- `VMSingle`
- `VMAgent`
- `VMNodeScrape`

The first one you need is **VMSingle**.
When you create a VMSingle resource, the operator provisions:

- a **Deployment** running a single-node VictoriaMetrics instance
- a **PersistentVolumeClaim** for data storage (if you configure storage)
- and a **Service** to expose it within the cluster.

Create a VMSingle resource:

```bash
{{ readFileBlock "solution/solve.sh" "createVmsingle" }}
```

Wait for the instance to become ready:

```bash
{{ readFileBlock "solution/solve.sh" "waitVmsingle" }}
```

::simple-task
---
:tasks: tasks
:name: verify_vmsingle_running
---
#active
Waiting for VictoriaMetrics to be running...

#completed
VictoriaMetrics is up and running.
::

The operator also created a Service for the instance:

```bash
{{ readFileBlock "solution/solve.sh" "getVmsingleSvc" }}
```

This is the endpoint that other components will use to push metrics to VictoriaMetrics.

To make the VictoriaMetrics API accessible outside the cluster, create an Ingress resource:

```bash
{{ readFileBlock "solution/solve.sh" "createIngress" }}
```

::simple-task
---
:tasks: tasks
:name: verify_ingress_created
---
#active
Waiting for the Ingress to be created...

#completed
Ingress is in place.
::

Verify you can access VictoriaMetrics from the terminal:

```bash
{{ readFileBlock "solution/solve.sh" "verifyIngress" }}
```

::remark-box
💡 `cplane-01` is the control plane node where the ingress controller is exposed.
::

## Deploying vmagent

VictoriaMetrics stores metrics, but it doesn't (usually) collect them on its own.
That's the job of **vmagent**,
a lightweight agent that scrapes metrics from targets and pushes them to VictoriaMetrics via [remote write](https://docs.victoriametrics.com/victoriametrics/data-ingestion/vmagent/).

The **VMAgent** CRD tells the operator to create a **Deployment** running vmagent,
preconfigured with the scrape targets and remote write destination you specify.

Create a VMAgent resource:

```bash
{{ readFileBlock "solution/solve.sh" "createVmagent" }}
```

::details-box
---
:summary: CRD breakdown
---

| Field | Purpose |
|---|---|
| `selectAllByDefault` | Automatically discover all VMServiceScrape, VMNodeScrape, VMPodScrape resources across namespaces |
| `replicaCount` | Number of vmagent replicas |
| `remoteWrite.url` | The VictoriaMetrics write endpoint |

With `selectAllByDefault: true`, vmagent picks up any scrape CRDs you create without needing explicit label selectors.
::

Wait for vmagent to become ready:

```bash
{{ readFileBlock "solution/solve.sh" "waitVmagent" }}
```

::simple-task
---
:tasks: tasks
:name: verify_vmagent_running
---
#active
Waiting for vmagent to be running...

#completed
vmagent is running.
::

## Configuring Kubernetes Metrics Scraping

vmagent is running, but it has no idea what to scrape yet.

If you've worked with Prometheus before, you might expect to write raw `scrape_configs` YAML.

The operator takes a different approach: you define **what to scrape** using CRDs, and the operator translates them into scrape configuration for vmagent automatically.

| CRD | What it scrapes |
|---|---|
| `VMNodeScrape` | Node-level endpoints (kubelet metrics, cadvisor) |
| `VMServiceScrape` | Kubernetes Services |
| `VMPodScrape` | Individual Pods (by label selector) |
| `VMStaticScrape` | Arbitrary static targets |

If you're familiar with the Prometheus Operator, these work like ServiceMonitors and PodMonitors,
but are managed by the VictoriaMetrics Operator instead.

Since you want to monitor the Kubernetes cluster itself, VMNodeScrape is the right choice.

Create two VMNodeScrape resources to collect **kubelet** and **cadvisor** metrics from every node:

```bash
{{ readFileBlock "solution/solve.sh" "createNodeScrape" }}
```

::details-box
---
:summary: What are kubelet metrics and cadvisor?
---

Every Kubernetes Node runs a **kubelet** that exposes metrics about Pod lifecycle, volume operations, and Node health at `/metrics`.

The kubelet also embeds **cadvisor**, which provides container-level resource usage metrics (CPU, memory, network, filesystem) at `/metrics/cadvisor`.

Together, these give you visibility into both the Kubernetes control loop and the actual resource consumption of your workloads.
::

::simple-task
---
:tasks: tasks
:name: verify_scrape_configured
---
#active
Waiting for scrape configuration to be created...

#completed
Scrape CRDs are in place.
::

vmagent automatically picks up these CRDs (thanks to `selectAllByDefault: true`) and starts scraping the kubelet and cadvisor endpoints on every Node.

::details-box
---
:summary: Scrape config
---

If you want to take a look at the generated scrape config, you can do so by running the following:

```bash
{{ readFileBlock "solution/solve.sh" "viewScrapeConfig" }}
```
::

## Querying Metrics

Give vmagent a few seconds to scrape and push data, then query:

```bash
{{ readFileBlock "solution/solve.sh" "queryUp" }}
```

You should see targets with `"__name__":"up"` and a value of `1` for each healthy scrape target.

Try some Kubernetes-specific queries:

**Number of running Nodes:**

```bash
{{ readFileBlock "solution/solve.sh" "queryNodes" }}
```

**Container memory usage:**

```bash
{{ readFileBlock "solution/solve.sh" "queryMemory" }}
```

## Summary

Congratulations! You've deployed a full VictoriaMetrics monitoring stack on Kubernetes using the VictoriaMetrics Operator.

Here's what you covered:

- **VictoriaMetrics Operator** manages VictoriaMetrics components through CRDs
- **VMSingle** deploys a single-node VictoriaMetrics instance with persistent storage
- **VMAgent** deploys vmagent with automatic scrape target discovery
- **VMNodeScrape** replaces raw scrape configs with declarative Kubernetes resources
- **Scrape discovery** is automatic: vmagent picks up new CRDs without restarts

## References

- [Operator documentation](https://docs.victoriametrics.com/operator/)
- [VictoriaMetrics Helm charts](https://docs.victoriametrics.com/helm/)
