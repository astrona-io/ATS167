# The Pod Lifecycle

A Pod does not jump straight from "created" to "running". It waits for a node, waits for its images, runs, and sometimes finishes or fails. When something goes wrong, the phase of the Pod and the state of its containers tell you where it stopped. This part shows the phases on real Pods.

## Pod phases

The `status.phase` field of a Pod holds one of five values:

- **Pending:** the API server accepted the Pod, but at least one container is not running yet. The Pod waits for a node, or the kubelet is still pulling an image.
- **Running:** the Pod is on a node and at least one container is running or starting.
- **Succeeded:** all containers ended with exit code 0 and will not restart.
- **Failed:** all containers ended, and at least one ended with an error.
- **Unknown:** the control plane cannot reach the node to get the state.

![Diagram: a Pod moves from Pending to Running, and then to Succeeded when every container exits with code 0, or to Failed when a container exits with an error](images/pod-phases.svg)

The drawing shows the usual path. A Pod whose containers restart forever, such as a web server, stays in `Running`.

## A Pod that finishes

Whether a Pod can reach `Succeeded` depends on its `restartPolicy`. The default, `Always`, restarts every container that stops. The value `Never` lets the containers stop for good. Open `probe.yaml` in `nano` and add this:

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: probe
  namespace: starfleet
spec:
  restartPolicy: Never
  containers:
  - name: check
    image: docker.io/library/busybox:1.37.0
    command: ["sh", "-c", "echo checking the hull; sleep 3; echo hull is fine"]
```

Apply it and list the Pod twice, a few seconds apart:

```sh
kubectl apply -f probe.yaml
kubectl -n starfleet get pod probe
```

```text
NAME    READY   STATUS              RESTARTS   AGE
probe   0/1     ContainerCreating   0          0s
```

```text
NAME    READY   STATUS      RESTARTS   AGE
probe   0/1     Completed   0          7s
```

The `STATUS` column is a short summary that `kubectl` builds from the phase and the container states. `ContainerCreating` belongs to the `Pending` phase; `Completed` is the `Succeeded` phase. The container's output is still there:

```sh
kubectl -n starfleet logs probe
```

```text
checking the hull
hull is fine
```

## A Pod that fails

When the command exits with an error, the Pod ends in `Failed`. A Pod `drifter` with the command `echo engine check failed; exit 1` and `restartPolicy: Never` shows `Error` in the `STATUS` column. Ask for the phase and the exit code directly:

```sh
kubectl -n starfleet get pod drifter -o jsonpath='{.status.phase} {.status.containerStatuses[0].state.terminated.exitCode}{"\n"}'
```

```text
Failed 1
```

Each container has its own state: `waiting`, `running` or `terminated`. A terminated state records the exit code and a reason.

## A Pod that waits for a node

A Pod stays `Pending` when the scheduler finds no node for it. This Pod asks for a node with the label `disktype: ssd`, which no node has:

```yaml
spec:
  nodeSelector:
    disktype: ssd
```

The events tell you why it waits:

```sh
kubectl -n starfleet describe pod shuttle
```

```text
...
Events:
  Type     Reason            Age   From               Message
  ----     ------            ----  ----               -------
  Warning  FailedScheduling  4s    default-scheduler  0/2 nodes are available: 1 node(s) didn't match Pod's node affinity/selector, 1 node(s) had untolerated taint(s). no new claims to deallocate, preemption: 0/2 nodes are available: 2 Preemption is not helpful for scheduling.
```

The worker node does not have the label, and the control plane node carries a taint that keeps ordinary Pods away. Clean up the three Pods:

```sh
kubectl -n starfleet delete pod probe drifter shuttle
```

You now know the phases of a Pod, how `restartPolicy` decides whether a Pod can finish, and where to look when a Pod waits. The next part puts two containers into one Pod.

## Common pitfalls

> [!WARNING]
> - `Completed`, `Error` and `ContainerCreating` are not phases. They are summaries in the `STATUS` column; the phase is in `status.phase`.
> - A Pod with the default `restartPolicy: Always` never reaches `Succeeded`. Use `Never` or `OnFailure` for a task that ends.
> - A `Pending` Pod is not broken by itself. Read its events in `kubectl describe` to find out what it waits for.
