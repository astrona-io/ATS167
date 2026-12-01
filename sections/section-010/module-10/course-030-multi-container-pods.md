# Multi-Container Pods

Most Pods run one container. Sometimes a main container needs a helper that must sit right next to it: a process that ships its logs, refreshes its files or checks it from the inside. Putting the helper in the same Pod gives both containers one network address and one lifetime. This part builds such a Pod and shows what the two containers share.

## Why two containers in one Pod

Containers in one Pod are scheduled together on the same node, start and stop with the Pod, and share its network namespace. A helper container that runs for the whole life of the Pod is often called a sidecar. Typical sidecars forward logs, act as a local proxy or reload configuration files.

Put two processes into one Pod only when they belong together. Two parts of an application that can scale on their own, such as a web front end and a database, belong in two separate Pods.

## Write the Pod

The Pod `shuttle` runs nginx in the container `web`, and a container `relay` that requests the nginx start page every five seconds. Open `shuttle.yaml` in `nano` and add this:

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: shuttle
  namespace: starfleet
spec:
  containers:
  - name: web
    image: docker.io/library/nginx:1.30.8-alpine
    ports:
    - containerPort: 80
  - name: relay
    image: docker.io/curlimages/curl:8.22.0
    command: ["sh", "-c", "while true; do curl -s -o /dev/null -w '%{http_code}\\n' http://localhost:80/; sleep 5; done"]
```

The `relay` container uses `localhost`, not a Pod IP address or a name. Apply the manifest and list the Pod:

```sh
kubectl apply -f shuttle.yaml
kubectl -n starfleet get pod shuttle
```

```text
NAME      READY   STATUS    RESTARTS   AGE
shuttle   2/2     Running   0          2s
```

`READY 2/2` counts both containers.

![Diagram: the Pod shuttle with one IP address; the relay container sends HTTP requests to localhost port 80, where the web container listens](images/two-container-pod.svg)

The drawing shows the shared network namespace. Port 80 belongs to the Pod, so `relay` reaches `web` on `localhost:80`.

## Read the logs of each container

With more than one container, `kubectl logs` needs the `-c` option to pick one. The `relay` container prints the HTTP status code of each request:

```sh
kubectl -n starfleet logs shuttle -c relay
```

```text
200
200
200
```

The `web` container logs each request it served:

```sh
kubectl -n starfleet logs shuttle -c web --tail=3
```

```text
::1 - - [01/Dec/2026:12:10:02 +0000] "GET / HTTP/1.1" 200 896 "-" "curl/8.22.0" "-"
::1 - - [01/Dec/2026:12:10:07 +0000] "GET / HTTP/1.1" 200 896 "-" "curl/8.22.0" "-"
::1 - - [01/Dec/2026:12:10:12 +0000] "GET / HTTP/1.1" 200 896 "-" "curl/8.22.0" "-"
```

The client address `::1` is the IPv6 form of `localhost`: the requests never left the Pod. The user agent `curl/8.22.0` shows that they came from the `relay` container. Without `-c`, `kubectl` picks the first container and says so with the line `Defaulted container "web" out of: web, relay`.

## Run a command in one container

`kubectl exec` also takes `-c`. Ask nginx for its page from inside `relay`:

```sh
kubectl -n starfleet exec shuttle -c relay -- curl -s http://localhost:80/
```

```text
<!DOCTYPE html>
<html>
<head>
<title>Welcome to nginx!</title>
...
```

The output is shortened. Clean up the Pod:

```sh
kubectl delete -f shuttle.yaml
```

## Init containers

A Pod can also list `initContainers`. They run one after the other before the main containers start, and each must exit with code 0. An init container fits a task that must finish first, such as waiting for a database or writing a configuration file to a shared volume. It does not run next to the main container, so it is not a sidecar.

You now know when two containers belong in one Pod, how they share `localhost`, and how to pick a container with `-c`. The summary page collects the key ideas of the module.

## Common pitfalls

> [!WARNING]
> - Two containers in one Pod cannot listen on the same port. They share one network namespace.
> - `kubectl logs` and `kubectl exec` without `-c` use the first container. Name the container you mean.
> - Do not put parts that scale on their own into one Pod. Each copy of the Pod copies every container in it.
