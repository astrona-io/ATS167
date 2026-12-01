#!/usr/bin/env bash
set -euo pipefail
context="kind-astro-ats-167-playground-010-02"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
# grep -q quits at the first match; with pipefail that can kill the writer (SIGPIPE).
has() { grep "$@" >/dev/null; }
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cat > "$work/bridge.yaml" <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: bridge
  namespace: starfleet
spec:
  replicas: 3
  selector:
    matchLabels:
      app: bridge
  template:
    metadata:
      labels:
        app: bridge
    spec:
      containers:
      - name: web
        image: docker.io/library/nginx:1.30.8-alpine
        ports:
        - containerPort: 80
YAML
kubectl apply -f "$work/bridge.yaml"
kubectl -n starfleet rollout status deployment/bridge --timeout=180s
kubectl -n starfleet scale deployment bridge --replicas=5
kubectl -n starfleet rollout status deployment/bridge --timeout=180s
kubectl -n starfleet set image deployment/bridge web=docker.io/library/nginx:1.31.10-alpine
kubectl -n starfleet rollout status deployment/bridge --timeout=180s
test "$(kubectl -n starfleet get replicasets -l app=bridge --no-headers | wc -l | tr -d ' ')" = 2 || fail 'two ReplicaSets after the rollout'
kubectl -n starfleet rollout undo deployment/bridge
kubectl -n starfleet rollout status deployment/bridge --timeout=180s
image=$(kubectl -n starfleet get deployment bridge -o jsonpath='{.spec.template.spec.containers[0].image}')
test "$image" = 'docker.io/library/nginx:1.30.8-alpine' || fail "image after undo is $image"
kubectl -n starfleet rollout history deployment/bridge | has '^3 ' || fail 'revision 3 after undo'
kubectl -n starfleet delete deployment bridge
echo 'PASS: smoke'
