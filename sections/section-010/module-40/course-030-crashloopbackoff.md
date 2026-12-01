# CrashLoopBackOff

`CrashLoopBackOff` is not an error of its own. It means: the container keeps stopping, the kubelet keeps restarting it, and it now waits longer before each new try. The real error is in the container's output and in its last state.

## A Deployment that crashes

Open `relay-deployment.yaml` in `nano` and add a Deployment whose nginx command has a mistake:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: relay
  namespace: starfleet
spec:
  replicas: 1
  selector:
    matchLabels:
      app: relay
  template:
    metadata:
      labels:
        app: relay
    spec:
      containers:
      - name: web
        image: docker.io/library/nginx:1.30.8-alpine
        command: ["nginx", "-g", "daemon off"]
        ports:
        - containerPort: 80
```

```sh
kubectl apply -f relay-deployment.yaml
```

Wait a minute or two and list the Pods a few times:

```sh
kubectl -n starfleet get pods
```

```text
NAME                     READY   STATUS             RESTARTS      AGE
relay-564684545b-d6wbj   0/1     CrashLoopBackOff   4 (74s ago)   2m36s
```

Between two tries, the status shows `Error`, the result of the last run, or `CrashLoopBackOff`, the wait before the next one. `RESTARTS` keeps growing.

## Step 1: read the container state

```sh
kubectl -n starfleet describe pod relay-564684545b-d6wbj
```

Use the Pod name from your own list. The output is shortened to the container state:

```text
    State:          Terminated
      Reason:       Error
      Exit Code:    1
    Last State:     Terminated
      Reason:       Error
      Exit Code:    1
    Ready:          False
    Restart Count:  3
```

The container exits with code 1 in the same second it started. That points at the program itself, not at a probe or memory. The reason tells which kind of problem it is:

| Reason or exit code | Likely cause |
|---|---|
| `Error`, a small exit code such as 1 | the program failed: wrong command, wrong config, missing file |
| `OOMKilled`, exit code 137 | the container went over its memory limit |
| `Completed`, exit code 0 | the program finished, but the Pod wants it to keep running |
| restarts with `failed liveness probe` events | the liveness probe fails |

The events at the end of the describe output show the back-off:

```text
  Warning  BackOff    8s (x3 over 43s)  kubelet            spec.containers{web}: Back-off restarting failed container web in pod relay-564684545b-d6wbj_starfleet(f88b4bc9-1ea7-4a37-87b0-0036f3527516)
```

The kubelet waits 10 seconds after the first crash, then 20, 40, 80, and at most 5 minutes.

![Diagram: the CrashLoopBackOff cycle: the container starts, exits with an error, the kubelet waits longer each time and starts it again](images/crashloop.svg)

## Step 2: read the logs

```sh
kubectl -n starfleet logs relay-564684545b-d6wbj
```

```text
2026/12/01 12:29:48 [emerg] 1#1: unexpected end of parameter, expecting ";" in command line
nginx: [emerg] unexpected end of parameter, expecting ";" in command line
```

`kubectl logs` shows the output of the newest container, even when it has already stopped. nginx says what is wrong: the directive given with `-g` must end with `;`.

When the container is running again between two crashes, `kubectl logs --previous` asks for the output of the try before. If the kubelet has already removed that old container, the answer is `unable to retrieve container logs`, and `kubectl logs` without `--previous` is the one to read.

## Step 3: fix the template and roll out

The Pod belongs to a Deployment, so fix the Deployment, not the Pod. Open `relay-deployment.yaml` in `nano` and add the missing `;`:

```yaml
        command: ["nginx", "-g", "daemon off;"]
```

```sh
kubectl apply -f relay-deployment.yaml
kubectl -n starfleet rollout status deployment/relay
kubectl -n starfleet get pods
```

```text
deployment.apps/relay configured
Waiting for deployment "relay" rollout to finish: 0 out of 1 new replicas have been updated...
Waiting for deployment "relay" rollout to finish: 1 old replicas are pending termination...
deployment "relay" successfully rolled out
NAME                     READY   STATUS        RESTARTS   AGE
relay-564684545b-d6wbj   0/1     Terminating   5          3m54s
relay-645779c665-kthm4   1/1     Running       0          2s
```

The output is shortened: repeated waiting lines are left out. The new Pod runs with `RESTARTS 0`, and the broken one goes away.

## Clean up

```sh
kubectl delete -f relay-deployment.yaml
```

```text
deployment.apps "relay" deleted from starfleet namespace
```

## Common pitfalls

> [!WARNING]
> - Deleting a crashing Pod of a Deployment does not help. The new Pod has the same template and crashes the same way.
> - `RESTARTS` counts restarts of the container in this Pod. A new Pod after a fix starts at 0 again.
> - A container that exits with code 0 also ends in `CrashLoopBackOff` in a Deployment. A Deployment expects programs that keep running; use a Job for one that finishes.
