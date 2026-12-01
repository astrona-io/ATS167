#!/usr/bin/env bash
set -euo pipefail
context="${ASTRONA_KUBE_CONTEXT:-kind-astro-ats-167-lab-010-01-01}"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
solution_directory="$(cd "$(dirname "$0")" && pwd)"
kubectl -n starfleet-167-010-01-01 delete pod shuttle --wait=true
kubectl apply -f "$solution_directory/shuttle-pod.yaml"
kubectl -n starfleet-167-010-01-01 wait --for=condition=Ready pod/shuttle --timeout=180s
