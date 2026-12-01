# Liveness And Readiness Probes

By default, the kubelet only knows whether a container's main process runs. A web server that hangs, or one that still loads its data, looks healthy to it. Probes let the kubelet ask the application itself.

## Two questions, two probes

- A **readiness probe** asks: may this container get traffic now? While it fails, the Pod shows `READY 0/1`, and Services send it no requests. The container is not restarted.
- A **liveness probe** asks: is this container still working? When it fails a few times in a row, the kubelet kills the container and starts it again.

![Diagram: a failing readiness probe takes the Pod out of traffic; a failing liveness probe restarts the container](images/probes.svg)

A probe can make an HTTP request (`httpGet`), open a TCP connection (`tcpSocket`) or run a command in the container (`exec`). A third kind, the startup probe, holds the other two back until a slow application has started.

## Add both probes

Open `scout-pod.yaml` in `nano` and add this:

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: scout
  namespace: starfleet
spec:
  containers:
  - name: web
    image: docker.io/library/nginx:1.30.8-alpine
    ports:
    - containerPort: 80
    readinessProbe:
      httpGet:
        path: /
        port: 80
      periodSeconds: 5
    livenessProbe:
      httpGet:
        path: /
        port: 80
      initialDelaySeconds: 5
      periodSeconds: 10
```

The timing fields:

- `initialDelaySeconds`: wait this long after the start before the first check.
- `periodSeconds`: check this often.
- `failureThreshold`: this many failures in a row count as failed. The default is 3.
- `timeoutSeconds`: give up on one check after this long. The default is 1.

Apply it:

```sh
kubectl apply -f scout-pod.yaml
kubectl -n starfleet get pod scout
```

```text
pod/scout created
NAME    READY   STATUS              RESTARTS   AGE
scout   0/1     ContainerCreating   0          0s
```

A moment later the Pod shows `READY 1/1`. `kubectl describe` prints both probes with all their settings, defaults included:

```sh
kubectl -n starfleet describe pod scout | grep -E 'Liveness|Readiness'
```

```text
    Liveness:       http-get http://:80/ delay=5s timeout=1s period=10s successThreshold=1 failureThreshold=3
    Readiness:      http-get http://:80/ delay=0s timeout=1s period=5s successThreshold=1 failureThreshold=3
```

## A readiness probe that fails

Delete the Pod, then open `scout-pod.yaml` in `nano` and point only the readiness probe at a page that does not exist:

```yaml
    readinessProbe:
      httpGet:
        path: /ready
        port: 80
```

```sh
kubectl -n starfleet delete pod scout
kubectl apply -f scout-pod.yaml
```

Wait half a minute, then look:

```sh
kubectl -n starfleet get pod scout
kubectl -n starfleet describe pod scout
```

```text
NAME    READY   STATUS    RESTARTS   AGE
scout   0/1     Running   0          30s
Events:
  Type     Reason     Age               From               Message
  ----     ------     ----              ----               -------
  Normal   Scheduled  30s               default-scheduler  Successfully assigned starfleet/scout to astro-ats-167-playground-010-04-worker
  Normal   Pulled     30s               kubelet            spec.containers{web}: Container image "docker.io/library/nginx:1.30.8-alpine" already present on machine and can be accessed by the pod
  Normal   Created    30s               kubelet            spec.containers{web}: Container created
  Normal   Started    29s               kubelet            spec.containers{web}: Container started
  Warning  Unhealthy  3s (x7 over 29s)  kubelet            spec.containers{web}: Readiness probe failed: HTTP probe failed with statuscode: 404
```

The describe output is shortened to the events. The container runs, with no restarts, but the Pod is not ready: nginx answers `/ready` with `404`, and any status from 200 to 399 counts as success.

## A liveness probe that fails

Delete the Pod again. In `scout-pod.yaml`, set the readiness path back to `/`, and point the liveness probe at port 8080, where nothing listens:

```yaml
    livenessProbe:
      httpGet:
        path: /
        port: 8080
```

```sh
kubectl -n starfleet delete pod scout
kubectl apply -f scout-pod.yaml
```

Wait a little more than a minute:

```sh
kubectl -n starfleet get pod scout
kubectl -n starfleet describe pod scout
```

```text
NAME    READY   STATUS    RESTARTS      AGE
scout   1/1     Running   2 (15s ago)   75s
Events:
  Type     Reason     Age                From               Message
  ----     ------     ----               ----               -------
  Normal   Scheduled  75s                default-scheduler  Successfully assigned starfleet/scout to astro-ats-167-playground-010-04-worker
  Normal   Pulled     15s (x3 over 75s)  kubelet            spec.containers{web}: Container image "docker.io/library/nginx:1.30.8-alpine" already present on machine and can be accessed by the pod
  Normal   Created    15s (x3 over 75s)  kubelet            spec.containers{web}: Container created
  Normal   Started    15s (x3 over 74s)  kubelet            spec.containers{web}: Container started
  Normal   Killing    15s (x2 over 45s)  kubelet            spec.containers{web}: Container web failed liveness probe, will be restarted
  Warning  Unhealthy  5s (x7 over 65s)   kubelet            spec.containers{web}: Liveness probe failed: Get "http://10.244.1.31:8080/": dial tcp 10.244.1.31:8080: connect: connection refused
```

The describe output is shortened to the events. nginx itself is fine and even ready, but the liveness probe fails three times in a row, so the kubelet kills and restarts the container, again and again. A wrong liveness probe turns a healthy application into a restarting one.

## Clean up

```sh
kubectl -n starfleet delete pod scout
```

```text
pod "scout" deleted from starfleet namespace
```

## Common pitfalls

> [!WARNING]
> - A liveness probe with a too short `initialDelaySeconds` can kill a slow application before it has started. Use a startup probe or a longer delay.
> - Do not make the liveness probe depend on other services, such as a database. When the database is down, every Pod restarts and nothing gets better.
> - The probe port is the port inside the container, here 80, not a Service port.
