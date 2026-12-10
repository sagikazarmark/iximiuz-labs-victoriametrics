#!/usr/bin/env bash
set -euo pipefail

if [[ -z ${VM_OPERATOR_VERSION:-} ]]; then
    VM_OPERATOR_VERSION=$(curl -s https://api.github.com/repos/VictoriaMetrics/operator/releases/latest | jq -r .tag_name)
fi

# The cluster can still be starting when a test runs this right after the session starts.
if ! timeout 300 bash -c "until kubectl get nodes > /dev/null 2>&1; do sleep 2; done"; then
    echo "The cluster did not answer within 5 minutes:" >&2
    kubectl get nodes >&2
    exit 1
fi

# @block:installOperator
kubectl apply -f "https://github.com/VictoriaMetrics/operator/releases/download/${VM_OPERATOR_VERSION?}/install-no-webhook.yaml"
# @endblock

# TODO: fix tests or something, because this always times out
kubectl -n vm wait --for=condition=Available deployment vm-operator --timeout 120s

# @block:waitOperator
kubectl -n vm wait --for=condition=Available deployment vm-operator
# @endblock

# @block:listCrds
kubectl api-resources | grep victoriametrics
# @endblock

# @block:createVmsingle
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
# @endblock

kubectl wait --for=create deployment vmsingle-victoriametrics

# @block:waitVmsingle
kubectl wait --for=condition=Available deployment vmsingle-victoriametrics
# @endblock

# @block:getVmsingleSvc
kubectl get svc vmsingle-victoriametrics
# @endblock

# @block:createIngress
kubectl apply -f - <<EOF
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: vmsingle-victoriametrics
spec:
  rules:
    - http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: vmsingle-victoriametrics
                port:
                  number: 8428
EOF
# @endblock

until curl -sf http://cplane-01/health > /dev/null 2>&1; do sleep 1; done

# @block:verifyIngress
curl http://cplane-01/health
# @endblock

# @block:createVmagent
kubectl apply -f - <<EOF
apiVersion: operator.victoriametrics.com/v1beta1
kind: VMAgent
metadata:
  name: vmagent
spec:
  selectAllByDefault: true
  replicaCount: 1
  remoteWrite:
    - url: "http://vmsingle-victoriametrics.default.svc.cluster.local:8428/api/v1/write"
EOF
# @endblock

kubectl wait --for=create deployment vmagent-vmagent

# @block:waitVmagent
kubectl wait --for=condition=Available deployment vmagent-vmagent
# @endblock

# @block:createNodeScrape
kubectl apply -f - <<EOF
apiVersion: operator.victoriametrics.com/v1beta1
kind: VMNodeScrape
metadata:
  name: kubelet-metrics
spec:
  scheme: https
  tlsConfig:
    caFile: /var/run/secrets/kubernetes.io/serviceaccount/ca.crt
  bearerTokenFile: /var/run/secrets/kubernetes.io/serviceaccount/token

---
apiVersion: operator.victoriametrics.com/v1beta1
kind: VMNodeScrape
metadata:
  name: kubelet-cadvisor
spec:
  scheme: https
  path: /metrics/cadvisor
  tlsConfig:
    caFile: /var/run/secrets/kubernetes.io/serviceaccount/ca.crt
  bearerTokenFile: /var/run/secrets/kubernetes.io/serviceaccount/token
EOF
# @endblock

kubectl wait --for=create secret vmagent-vmagent

# @block:viewScrapeConfig
kubectl get secret vmagent-vmagent -o jsonpath={'.data.vmagent\.yaml\.gz'} | base64 --decode | gunzip | yq
# @endblock

# @block:queryUp
curl -s 'http://cplane-01/api/v1/query?query=up' | jq
# @endblock

# @block:queryNodes
curl -s 'http://cplane-01/api/v1/query?query=count(kubelet_node_name)' | jq
# @endblock

# @block:queryMemory
curl -s 'http://cplane-01/api/v1/query?query=sum(container_memory_working_set_bytes)by(pod)' | jq
# @endblock
