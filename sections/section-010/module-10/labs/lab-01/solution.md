# Run A Two-Container Pod — Solution

You solve this lab with `nano`, `kubectl delete` and `kubectl apply`. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing.

## Step 1: look at the starting state

```sh
kubectl -n starfleet-167-010-01-01 get pod shuttle
cat ~/resources/shuttle-pod.yaml
```

The Pod shows `READY 1/1`: it has only the `web` container.

## Step 2: add the relay container (check `two-containers`)

Open the manifest in `nano`:

```sh
nano ~/resources/shuttle-pod.yaml
```

Add the second container at the end of the `containers` list, at the same indentation as `- name: web`:

```yaml
  - name: relay
    image: docker.io/curlimages/curl:8.22.0
    command: ["sh", "-c", "while true; do curl -s -o /dev/null -w '%{http_code}\\n' http://localhost:80/; sleep 5; done"]
```

Save with Ctrl+O and Enter, and leave with Ctrl+X. A running Pod cannot gain a container, so `kubectl apply` alone fails with `pod updates may not add or remove containers`. Delete the Pod, then create it from the manifest:

```sh
kubectl -n starfleet-167-010-01-01 delete pod shuttle
kubectl apply -f ~/resources/shuttle-pod.yaml
kubectl -n starfleet-167-010-01-01 get pod shuttle
```

Wait until the Pod shows `READY 2/2`.

## Step 3: check the requests over localhost (check `localhost-requests`)

After a few seconds, both containers show the traffic:

```sh
kubectl -n starfleet-167-010-01-01 logs shuttle -c relay
kubectl -n starfleet-167-010-01-01 logs shuttle -c web --tail=3
```

`relay` prints `200` for each request. `web` logs `"GET / HTTP/1.1" 200` lines from `::1` or `127.0.0.1`, the `localhost` address, with the user agent `curl/8.22.0`.

## Step 4: submit

```sh
astrona submit --watch
astrona submit
```

## Common pitfalls

> [!WARNING]
> - `kubectl apply` cannot add a container to a running Pod. Delete the Pod first.
> - A wrong indentation puts `relay` outside the `containers` list. Keep `- name: relay` at the same level as `- name: web`.
> - The curl image has no shell loop of its own; without the `command`, the container runs `curl` once and exits, and the Pod goes into `CrashLoopBackOff`.
