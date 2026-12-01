#!/usr/bin/env bash
set -euo pipefail
context="${ASTRONA_KUBE_CONTEXT:-kind-astro-ats-167-lab-010-03-01}"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
solution_directory="$(cd "$(dirname "$0")" && pwd)"
kubectl apply -f "$solution_directory/beacon-cronjob.yaml"
job=""
for attempt in $(seq 1 60); do
  job=$(kubectl -n starfleet-167-010-03-01 get jobs -o jsonpath='{range .items[?(@.status.succeeded==1)]}{.metadata.name}{"\n"}{end}' | grep -E '^beacon-[0-9]+$' | tail -n 1 || true)
  [ -n "$job" ] && break
  sleep 5
done
[ -n "$job" ] || { echo 'no successful run of beacon' >&2; exit 1; }
kubectl -n starfleet-167-010-03-01 create configmap beacon-report --from-literal=job="$job" --dry-run=client -o yaml | kubectl apply -f -
