# DaemonSets

Some programs must run on every node: a log collector that reads the node's log files, a monitoring agent, a network plugin. A DaemonSet runs exactly one Pod on each node. When a node joins the cluster, the DaemonSet adds a Pod there; when a node leaves, its Pod goes with it.

## Write a DaemonSet

Open `sentry-daemonset.yaml` in `nano` and add this:

```yaml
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
        command: ["sh", "-c", "echo watching node $NODE_NAME; sleep 3600"]
        env:
        - name: NODE_NAME
          valueFrom:
            fieldRef:
              fieldPath: spec.nodeName
```

It looks like a Deployment without `replicas`: the number of nodes decides the number of Pods. The `env` entry with `fieldRef` hands the name of the node to the container, so each Pod can say where it runs.

```sh
kubectl apply -f sentry-daemonset.yaml
kubectl -n starfleet rollout status daemonset/sentry
kubectl -n starfleet get daemonset sentry
```

```text
daemonset.apps/sentry created
Waiting for daemon set spec update to be observed...
Waiting for daemon set "sentry" rollout to finish: 0 of 2 updated pods are available...
Waiting for daemon set "sentry" rollout to finish: 1 of 2 updated pods are available...
daemon set "sentry" successfully rolled out
NAME     DESIRED   CURRENT   READY   UP-TO-DATE   AVAILABLE   NODE SELECTOR   AGE
sentry   2         2         2       2            2           <none>          2s
```

`DESIRED` is 2. See where the Pods run:

```sh
kubectl -n starfleet get pods -l app=sentry -o wide
```

```text
NAME           READY   STATUS    RESTARTS   AGE   IP            NODE                                      NOMINATED NODE   READINESS GATES
sentry-bnlp8   1/1     Running   0          2s    10.244.3.7    astro-ats-167-playground-010-03-worker2   <none>           <none>
sentry-sn7qh   1/1     Running   0          2s    10.244.1.27   astro-ats-167-playground-010-03-worker    <none>           <none>
```

One Pod on each worker. Each Pod reports its own node:

```sh
kubectl -n starfleet logs sentry-bnlp8
```

```text
watching node astro-ats-167-playground-010-03-worker2
```

![Diagram: the DaemonSet sentry runs one Pod on each worker node and none on the control plane node, because of its taint](images/daemonset-per-node.svg)

## Why the control plane node has no Pod

The playground has three nodes, but `DESIRED` is 2. List the taints of the nodes:

```sh
kubectl get nodes -o 'custom-columns=NAME:.metadata.name,TAINTS:.spec.taints[*].key'
```

```text
NAME                                            TAINTS
astro-ats-167-playground-010-03-control-plane   node-role.kubernetes.io/control-plane
astro-ats-167-playground-010-03-worker          <none>
astro-ats-167-playground-010-03-worker2         <none>
```

A taint keeps Pods away from a node, unless a Pod has a matching toleration. The control plane node carries the taint `node-role.kubernetes.io/control-plane` with the effect `NoSchedule`, so ordinary Pods stay off it. A node agent that must also run there adds a toleration. Open `sentry-daemonset.yaml` in `nano` and add `tolerations` under the Pod `spec`, above `containers`:

```yaml
    spec:
      tolerations:
      - key: node-role.kubernetes.io/control-plane
        operator: Exists
        effect: NoSchedule
      containers:
```

Apply it and look again:

```sh
kubectl apply -f sentry-daemonset.yaml
kubectl -n starfleet rollout status daemonset/sentry
kubectl -n starfleet get daemonset sentry
kubectl -n starfleet get pods -l app=sentry -o wide
```

```text
daemonset.apps/sentry configured
NAME     DESIRED   CURRENT   READY   UP-TO-DATE   AVAILABLE   NODE SELECTOR   AGE
sentry   3         3         3       3            3           <none>          75s
NAME           READY   STATUS    RESTARTS   AGE   IP            NODE                                            NOMINATED NODE   READINESS GATES
sentry-dkq6x   1/1     Running   0          33s   10.244.3.8    astro-ats-167-playground-010-03-worker2         <none>           <none>
sentry-h55t7   1/1     Running   0          1s    10.244.1.28   astro-ats-167-playground-010-03-worker          <none>           <none>
sentry-nvwwq   1/1     Running   0          66s   10.244.0.5    astro-ats-167-playground-010-03-control-plane   <none>           <none>
```

The output is shortened: the waiting lines of `rollout status` are left out. Three Pods now, one per node. The change to the template also replaced the two worker Pods one at a time: a DaemonSet does rolling updates like a Deployment.

A `nodeSelector` in the template works the other way round: it limits the DaemonSet to the nodes with a given label, such as only the nodes with a GPU.

## Clean up

```sh
kubectl delete -f sentry-daemonset.yaml
```

```text
daemonset.apps "sentry" deleted from starfleet namespace
```

## Common pitfalls

> [!WARNING]
> - A DaemonSet has no `replicas` field. Its Pod count follows the nodes that match.
> - Without a toleration, a DaemonSet skips tainted nodes such as the control plane. Check `DESIRED` against the number of nodes.
> - Use a DaemonSet for a per-node agent, not for scaling an application. A web server that needs more copies belongs in a Deployment.
