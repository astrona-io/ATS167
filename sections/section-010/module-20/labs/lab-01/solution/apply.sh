#!/usr/bin/env bash
set -euo pipefail
context="${ASTRONA_KUBE_CONTEXT:-kind-astro-ats-167-lab-010-02-01}"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
solution_directory="$(cd "$(dirname "$0")" && pwd)"
kubectl -n starfleet-167-010-02-01 scale deployment bridge --replicas=4
kubectl -n starfleet-167-010-02-01 rollout status deployment/bridge --timeout=180s
kubectl -n starfleet-167-010-02-01 set image deployment/bridge web=docker.io/library/nginx:1.31.10-alpine
kubectl -n starfleet-167-010-02-01 rollout status deployment/bridge --timeout=180s
kubectl -n starfleet-167-010-02-01 rollout undo deployment/bridge
kubectl -n starfleet-167-010-02-01 rollout status deployment/bridge --timeout=180s
