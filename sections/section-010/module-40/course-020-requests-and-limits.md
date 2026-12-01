# Requests And Limits

Every container uses CPU and memory from its node. Requests and limits tell Kubernetes how much a container needs and how much it may take.

## What each one does

- A **request** is what the container needs. The scheduler adds up the requests of all Pods on a node and only places a new Pod where its requests still fit.
- A **limit** is the most the container may use. The kubelet and the container runtime enforce it on the node.

The two resources behave differently at the limit:

- **CPU** is shared time. A container that wants more than its limit is slowed down, or throttled. It keeps running.
- **Memory** cannot be taken back. A container that uses more than its memory limit is killed, with the reason `OOMKilled`.

CPU is counted in cores: `1` is one core, and `100m`, 100 millicores, is a tenth of a core. Memory is counted in bytes, usually with `Mi` (mebibytes) or `Gi` (gibibytes).

## Set requests and limits

Open `cargo-pod.yaml` in `nano` and add this:

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: cargo
  namespace: starfleet
spec:
  containers:
  - name: web
    image: docker.io/library/nginx:1.30.8-alpine
    resources:
      requests:
        cpu: 100m
        memory: 64Mi
      limits:
        cpu: 250m
        memory: 128Mi
```

```sh
kubectl apply -f cargo-pod.yaml
kubectl -n starfleet describe pod cargo
```

The output is shortened to the resources and the QoS class:

```text
    Limits:
      cpu:     250m
      memory:  128Mi
    Requests:
      cpu:        100m
      memory:     64Mi
QoS Class:                   Burstable
```

## QoS classes

Kubernetes sorts every Pod into a quality of service (QoS) class, from its requests and limits:

| Class | When | Under memory pressure |
|---|---|---|
| `Guaranteed` | every container has requests equal to limits, for CPU and memory | evicted last |
| `Burstable` | at least one request or limit, but not Guaranteed | evicted in between |
| `BestEffort` | no requests and no limits at all | evicted first |

`cargo` is `Burstable`: it asks for less than its limits.

## What the node has left

The node lists the sum of all requests and limits on it. Use your own worker's name; the output is shortened:

```sh
kubectl describe node astro-ats-167-playground-010-04-worker
```

```text
Allocated resources:
  (Total limits may be over 100 percent, i.e., overcommitted.)
  Resource           Requests    Limits
  --------           --------    ------
  cpu                200m (3%)   350m (5%)
  memory             114Mi (0%)  178Mi (0%)
```

The node also runs `kindnet` and `kube-proxy`, which add their own requests. The percentages depend on your computer: a kind node sees all CPUs and memory of the machine it runs on.

## A Pod that asks for too much

Open `freighter-pod.yaml` in `nano` and add a Pod that requests 64 CPU cores:

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: freighter
  namespace: starfleet
spec:
  containers:
  - name: freighter
    image: docker.io/library/nginx:1.30.8-alpine
    resources:
      requests:
        cpu: "64"
```

```sh
kubectl apply -f freighter-pod.yaml
kubectl -n starfleet get pod freighter
kubectl -n starfleet describe pod freighter
```

```text
pod/freighter created
NAME        READY   STATUS    RESTARTS   AGE
freighter   0/1     Pending   0          3s
Events:
  Type     Reason            Age   From               Message
  ----     ------            ----  ----               -------
  Warning  FailedScheduling  3s    default-scheduler  0/2 nodes are available: 1 Insufficient cpu, 1 node(s) had untolerated taint(s). no new claims to deallocate, preemption: 0/2 nodes are available: 2 Preemption is not helpful for scheduling.
```

The describe output is shortened to the events. The worker has too little CPU, and the control plane node is tainted, so the Pod waits in `Pending`.

## A container over its memory limit

Open `hog-pod.yaml` in `nano` and add a Pod that reads 200 MiB into memory with a limit of 64 MiB:

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: hog
  namespace: starfleet
spec:
  restartPolicy: Never
  containers:
  - name: hog
    image: docker.io/library/busybox:1.37.0
    command: ["sh", "-c", "echo filling memory; head -c 200m /dev/zero | tail > /dev/null"]
    resources:
      requests:
        memory: 32Mi
      limits:
        memory: 64Mi
```

`tail` keeps the last lines of its input in memory, and `/dev/zero` has no line breaks, so it tries to hold all 200 MiB.

```sh
kubectl apply -f hog-pod.yaml
kubectl -n starfleet get pod hog
kubectl -n starfleet describe pod hog
```

```text
pod/hog created
NAME   READY   STATUS      RESTARTS   AGE
hog    0/1     OOMKilled   0          10s
    State:          Terminated
      Reason:       OOMKilled
      Exit Code:    137
```

The describe output is shortened to the container state. Exit code 137 is 128 plus 9: the kernel ended the process with the signal `SIGKILL`.

## Clean up

```sh
kubectl -n starfleet delete pod cargo hog freighter
```

```text
pod "cargo" deleted from starfleet namespace
pod "hog" deleted from starfleet namespace
pod "freighter" deleted from starfleet namespace
```

## Common pitfalls

> [!WARNING]
> - `cpu: 1` is a whole core and `cpu: 1m` is a thousandth of one. Check the `m`.
> - Memory `128M` and `128Mi` differ: `M` is 1000 × 1000 bytes, `Mi` is 1024 × 1024.
> - A limit without a request sets the request to the same value. A low limit then also blocks scheduling on a busy node.
