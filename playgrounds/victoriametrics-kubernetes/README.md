## What's Included

A multi-node Kubernetes cluster with the [VictoriaMetrics Operator](https://docs.victoriametrics.com/operator/) pre-installed.

| Machine | Role |
|---------|------|
| dev-machine | Your workstation |
| cplane-01 | Control plane node |
| node-01, node-02 | Worker nodes |

The VictoriaMetrics Operator is installed in the `vm` namespace using the upstream release manifests.
No VictoriaMetrics components are deployed: that's your job.

**Operator version: @data.bake.vmOperatorVersion@**

## 🎯 Getting Started

### Check Operator

1. Verify the cluster is ready:

```bash
kubectl get nodes
```

2. Check that the VM Operator is running:

```bash
kubectl -n vm get pods
```

3. Explore the available CRDs:

```bash
kubectl api-resources | grep victoriametrics
```

### Deploy a Single-Node VictoriaMetrics Instance

```bash
kubectl apply -f - <<EOF
apiVersion: operator.victoriametrics.com/v1beta1
kind: VMSingle
metadata:
  name: victoriametrics
spec:
  retentionPeriod: "7d"
  storage:
    accessModes:
      - ReadWriteOnce
    resources:
      requests:
        storage: 2Gi
EOF
```

Wait for it come up:

```bash
kubectl wait pods -l app.kubernetes.io/name=vmsingle --for=condition=Ready
```

### Scrape kubelet Metrics from Every Node

```bash
kubectl apply -f - <<EOF
apiVersion: operator.victoriametrics.com/v1beta1
kind: VMAgent
metadata:
  name: vmagent
spec:
  selectAllByDefault: true
  replicaCount: 1
  remoteWrite:
    - url: "http://vmsingle-victoriametrics.default.svc:8428/api/v1/write"

---
apiVersion: operator.victoriametrics.com/v1beta1
kind: VMNodeScrape
metadata:
  name: kubelet-metrics
spec:
  scheme: https
  tlsConfig:
    insecureSkipVerify: true
    caFile: /var/run/secrets/kubernetes.io/serviceaccount/ca.crt
  bearerTokenFile: /var/run/secrets/kubernetes.io/serviceaccount/token
  interval: 15s
EOF
```

### Query Metrics

Start a port forward to query VictoriaMetrics:

```bash
kubectl port-forward svc/vmsingle-victoriametrics 8428:8428 &
```

```bash
curl -s 'http://localhost:8428/api/v1/query?query=up' | jq
```

## 📚 Learn More

- [VM Operator](https://docs.victoriametrics.com/operator/)
- [VM Operator Quick Start](https://docs.victoriametrics.com/operator/quick-start/)
- [CRD reference](https://docs.victoriametrics.com/operator/api/)
- [Documentation](https://docs.victoriametrics.com)

## 🧩 Related Content

### 🧪 Playgrounds

- [VictoriaMetrics](https://labs.iximiuz.com/playgrounds/{% nameOf "playground" "victoriametrics" %})
- [VictoriaMetrics Cluster](https://labs.iximiuz.com/playgrounds/{% nameOf "playground" "victoriametrics-cluster" %})

**Happy learning! 🚀**
