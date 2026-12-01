#!/usr/bin/env bash
set -euo pipefail
context="kind-astro-ats-167-playground-010-01"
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
apiVersion: v1
kind: Pod
metadata:
  name: bridge
  namespace: starfleet
spec:
  containers:
  - name: web
    image: docker.io/library/nginx:1.30.8-alpine
YAML
kubectl apply -f "$work/bridge.yaml"
kubectl -n starfleet wait --for=condition=Ready pod/bridge --timeout=120s
kubectl -n starfleet run probe --image=docker.io/library/busybox:1.37.0 --restart=Never -- sh -c 'echo hull is fine'
kubectl -n starfleet wait --for=jsonpath='{.status.phase}'=Succeeded pod/probe --timeout=120s
kubectl -n starfleet logs probe | has 'hull is fine' || fail 'probe log'
kubectl -n starfleet run drifter --image=docker.io/library/busybox:1.37.0 --restart=Never -- sh -c 'exit 1'
kubectl -n starfleet wait --for=jsonpath='{.status.phase}'=Failed pod/drifter --timeout=120s
cat > "$work/shuttle.yaml" <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: shuttle
  namespace: starfleet
spec:
  containers:
  - name: web
    image: docker.io/library/nginx:1.30.8-alpine
  - name: relay
    image: docker.io/curlimages/curl:8.22.0
    command: ["sh", "-c", "while true; do curl -s -o /dev/null -w '%{http_code}\\n' http://localhost:80/; sleep 5; done"]
YAML
kubectl apply -f "$work/shuttle.yaml"
kubectl -n starfleet wait --for=condition=Ready pod/shuttle --timeout=120s
sleep 8
kubectl -n starfleet logs shuttle -c relay | has '^200$' || fail 'relay reaches web on localhost'
kubectl -n starfleet exec shuttle -c relay -- curl -s http://localhost:80/ | has 'Welcome to nginx' || fail 'exec in relay'
kubectl -n starfleet delete pod bridge probe drifter shuttle
echo 'PASS: smoke'
