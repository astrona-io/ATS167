#!/usr/bin/env bash
set -euo pipefail
context="kind-astro-ats-167-playground-010-03"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
# grep -q quits at the first match; with pipefail that can kill the writer (SIGPIPE).
has() { grep "$@" >/dev/null; }
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cat > "$work/survey.yaml" <<'YAML'
apiVersion: batch/v1
kind: Job
metadata:
  name: survey
  namespace: starfleet
spec:
  completions: 3
  parallelism: 2
  template:
    spec:
      restartPolicy: Never
      containers:
      - name: scan
        image: docker.io/library/busybox:1.37.0
        command: ["sh", "-c", "echo sector clear"]
YAML
kubectl apply -f "$work/survey.yaml"
kubectl -n starfleet wait --for=condition=Complete job/survey --timeout=180s
cat > "$work/beacon.yaml" <<'YAML'
apiVersion: batch/v1
kind: CronJob
metadata:
  name: beacon
  namespace: starfleet
spec:
  schedule: "*/1 * * * *"
  jobTemplate:
    spec:
      template:
        spec:
          restartPolicy: OnFailure
          containers:
          - name: signal
            image: docker.io/library/busybox:1.37.0
            command: ["sh", "-c", "echo beacon signal sent"]
YAML
kubectl apply -f "$work/beacon.yaml"
kubectl -n starfleet create job beacon-manual --from=cronjob/beacon
kubectl -n starfleet wait --for=condition=Complete job/beacon-manual --timeout=120s
kubectl -n starfleet logs job/beacon-manual | has 'beacon signal sent' || fail 'manual CronJob run'
cat > "$work/sentry.yaml" <<'YAML'
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: sentry
  namespace: starfleet
spec:
  selector:
    matchLabels:
      app: sentry
  template:
    metadata:
      labels:
        app: sentry
    spec:
      containers:
      - name: watch
        image: docker.io/library/busybox:1.37.0
        command: ["sh", "-c", "sleep 3600"]
YAML
kubectl apply -f "$work/sentry.yaml"
kubectl -n starfleet rollout status daemonset/sentry --timeout=180s
test "$(kubectl -n starfleet get daemonset sentry -o jsonpath='{.status.numberReady}')" = 2 || fail 'one sentry Pod on each worker'
kubectl -n starfleet delete daemonset sentry
kubectl -n starfleet delete cronjob beacon
kubectl -n starfleet delete job survey
echo 'PASS: smoke'
