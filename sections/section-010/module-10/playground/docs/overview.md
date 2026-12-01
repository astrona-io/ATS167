# Playground Guide: Create Pods And Watch Their Phases

This playground is a kind cluster with one control plane node and one worker node, and an empty namespace `starfleet`. You create every Pod yourself while you read the module.

## Connect to the playground

The terminal of the browser workspace is already connected. To work from a shell on your own computer instead, select the playground's kubeconfig and check the context:

```sh
export KUBECONFIG="$(astrona kubeconfig ats-167-playground-010-01)"
test "$(kubectl config current-context)" = "kind-astro-ats-167-playground-010-01" || exit 1
```

## A first Pod

Write `bridge-pod.yaml` with one `web` container (`docker.io/library/nginx:1.30.8-alpine`), then:

```sh
kubectl apply -f bridge-pod.yaml
kubectl -n starfleet get pod bridge -o wide
kubectl -n starfleet describe pod bridge
```

## Phases

Quick Pods for the phases, made with `kubectl run`:

```sh
kubectl -n starfleet run probe --image=docker.io/library/busybox:1.37.0 --restart=Never -- sh -c 'echo checking the hull; sleep 3; echo hull is fine'
kubectl -n starfleet run drifter --image=docker.io/library/busybox:1.37.0 --restart=Never -- sh -c 'echo engine check failed; exit 1'
kubectl -n starfleet get pods
kubectl -n starfleet get pod drifter -o jsonpath='{.status.phase}{"\n"}'
```

## Two containers

Write `shuttle.yaml` with the containers `web` and `relay` (`docker.io/curlimages/curl:8.22.0`), then:

```sh
kubectl apply -f shuttle.yaml
kubectl -n starfleet logs shuttle -c relay
kubectl -n starfleet logs shuttle -c web --tail=3
kubectl -n starfleet exec shuttle -c relay -- curl -s http://localhost:80/
```

## Clean up

```sh
kubectl -n starfleet delete pods --all
```

The summary page of the module removes the playground.
