# Playground Guide: Health Checks And Resources

This playground is a kind cluster with one control plane node and one worker node, and an empty namespace `starfleet`. The images `docker.io/library/nginx:1.30.8-alpine` and `docker.io/library/busybox:1.37.0` are already loaded on the nodes, and the default StorageClass `standard` creates volumes on the node.

## Connect to the playground

The terminal of the browser workspace is already connected. To work from a shell on your own computer instead, select the playground's kubeconfig and check the context:

```sh
export KUBECONFIG="$(astrona kubeconfig ats-167-playground-010-04)"
test "$(kubectl config current-context)" = "kind-astro-ats-167-playground-010-04" || exit 1
```

## Probes

```sh
kubectl apply -f scout-pod.yaml
kubectl -n starfleet describe pod scout
```

## Requests and limits

```sh
kubectl apply -f cargo-pod.yaml
kubectl -n starfleet get pod cargo -o jsonpath='{.status.qosClass}'
kubectl describe node astro-ats-167-playground-010-04-worker
```

## CrashLoopBackOff

```sh
kubectl -n starfleet get pods
kubectl -n starfleet describe pod <pod-name>
kubectl -n starfleet logs <pod-name>
```

## StatefulSets

```sh
kubectl apply -f vault-statefulset.yaml
kubectl -n starfleet get statefulset,pods,pvc
```

## Clean up

```sh
kubectl -n starfleet delete pods,deployments,statefulsets,services --all
kubectl -n starfleet delete pvc --all
```

The summary page of the module removes the playground.
