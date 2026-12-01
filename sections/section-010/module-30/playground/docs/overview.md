# Playground Guide: Jobs, CronJobs And DaemonSets

This playground is a kind cluster with one control plane node and two worker nodes, and an empty namespace `starfleet`. The image `docker.io/library/busybox:1.37.0` is already loaded on the nodes.

## Connect to the playground

The terminal of the browser workspace is already connected. To work from a shell on your own computer instead, select the playground's kubeconfig and check the context:

```sh
export KUBECONFIG="$(astrona kubeconfig ats-167-playground-010-03)"
test "$(kubectl config current-context)" = "kind-astro-ats-167-playground-010-03" || exit 1
```

## Jobs

```sh
kubectl apply -f survey-job.yaml
kubectl -n starfleet wait --for=condition=Complete job/survey --timeout=120s
kubectl -n starfleet logs job/survey
```

## CronJobs

```sh
kubectl apply -f beacon-cronjob.yaml
kubectl -n starfleet get cronjob,jobs
kubectl -n starfleet create job beacon-manual --from=cronjob/beacon
```

## DaemonSets

```sh
kubectl apply -f sentry-daemonset.yaml
kubectl -n starfleet get pods -l app=sentry -o wide
kubectl get nodes -o 'custom-columns=NAME:.metadata.name,TAINTS:.spec.taints[*].key'
```

## Clean up

```sh
kubectl -n starfleet delete jobs,cronjobs,daemonsets --all
```

The summary page of the module removes the playground.
