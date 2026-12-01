# Playground Guide: Scale, Roll Out And Roll Back

This playground is a kind cluster with one control plane node and one worker node, and an empty namespace `starfleet`. The images `docker.io/library/nginx:1.30.8-alpine` and `docker.io/library/nginx:1.31.10-alpine` are already loaded on the nodes.

## Connect to the playground

The terminal of the browser workspace is already connected. To work from a shell on your own computer instead, select the playground's kubeconfig and check the context:

```sh
export KUBECONFIG="$(astrona kubeconfig ats-167-playground-010-02)"
test "$(kubectl config current-context)" = "kind-astro-ats-167-playground-010-02" || exit 1
```

## Create and scale

Write `bridge-deployment.yaml` with three replicas of `docker.io/library/nginx:1.30.8-alpine`, then:

```sh
kubectl apply -f bridge-deployment.yaml
kubectl -n starfleet rollout status deployment/bridge
kubectl -n starfleet scale deployment bridge --replicas=5
kubectl -n starfleet get replicasets
```

## Roll out and roll back

```sh
kubectl -n starfleet set image deployment/bridge web=docker.io/library/nginx:1.31.10-alpine
kubectl -n starfleet rollout status deployment/bridge
kubectl -n starfleet get replicasets -o wide
kubectl -n starfleet rollout history deployment/bridge
kubectl -n starfleet rollout undo deployment/bridge
```

## Clean up

```sh
kubectl -n starfleet delete deployment bridge
```

The summary page of the module removes the playground.
