#!/usr/bin/env bash
set -euo pipefail
context="kind-astro-ats-167-playground-010-04"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cat > "$work/scout.yaml" <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: scout
  namespace: starfleet
spec:
  containers:
  - name: web
    image: docker.io/library/nginx:1.30.8-alpine
    resources:
      requests:
        cpu: 100m
        memory: 64Mi
      limits:
        cpu: 250m
        memory: 128Mi
    readinessProbe:
      httpGet:
        path: /
        port: 80
      periodSeconds: 5
    livenessProbe:
      httpGet:
        path: /
        port: 80
      initialDelaySeconds: 5
      periodSeconds: 10
YAML
kubectl apply -f "$work/scout.yaml"
kubectl -n starfleet wait --for=condition=Ready pod/scout --timeout=120s
test "$(kubectl -n starfleet get pod scout -o jsonpath='{.status.qosClass}')" = Burstable || fail 'QoS class Burstable'
kubectl -n starfleet delete pod scout
cat > "$work/vault.yaml" <<'YAML'
apiVersion: v1
kind: Service
metadata:
  name: vault
  namespace: starfleet
spec:
  clusterIP: None
  selector:
    app: vault
---
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: vault
  namespace: starfleet
spec:
  serviceName: vault
  replicas: 1
  selector:
    matchLabels:
      app: vault
  template:
    metadata:
      labels:
        app: vault
    spec:
      containers:
      - name: store
        image: docker.io/library/busybox:1.37.0
        command: ["sh", "-c", "date >> /data/starts; sleep 3600"]
        volumeMounts:
        - name: data
          mountPath: /data
  volumeClaimTemplates:
  - metadata:
      name: data
    spec:
      accessModes: ["ReadWriteOnce"]
      resources:
        requests:
          storage: 100Mi
YAML
kubectl apply -f "$work/vault.yaml"
kubectl -n starfleet rollout status statefulset/vault --timeout=180s
test "$(kubectl -n starfleet get pvc data-vault-0 -o jsonpath='{.status.phase}')" = Bound || fail 'claim data-vault-0 is bound'
kubectl delete -f "$work/vault.yaml"
kubectl -n starfleet delete pvc data-vault-0
echo 'PASS: smoke'
