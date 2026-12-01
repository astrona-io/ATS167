# Roll Out A New Version And Roll Back — Solution

You solve this lab with `kubectl scale`, `kubectl set image` and `kubectl rollout`. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing.

## Step 1: look at the starting state

```sh
kubectl -n starfleet-167-010-02-01 get deployment bridge
kubectl -n starfleet-167-010-02-01 rollout history deployment/bridge
```

The Deployment shows `3/3`, and the history has one revision.

## Step 2: scale to 4 replicas (check `scaled`)

```sh
kubectl -n starfleet-167-010-02-01 scale deployment bridge --replicas=4
kubectl -n starfleet-167-010-02-01 rollout status deployment/bridge
```

Wait for `successfully rolled out`. You can also set `replicas: 4` in `~/resources/bridge-deployment.yaml` with `nano` and apply the file.

## Step 3: roll out nginx 1.31.10 (check `rolled-out`)

```sh
kubectl -n starfleet-167-010-02-01 set image deployment/bridge web=docker.io/library/nginx:1.31.10-alpine
kubectl -n starfleet-167-010-02-01 rollout status deployment/bridge
kubectl -n starfleet-167-010-02-01 get replicasets -o wide
```

A second ReplicaSet with the new image now runs the 4 Pods, and the old one is at zero.

## Step 4: roll back (check `rolled-back`)

```sh
kubectl -n starfleet-167-010-02-01 rollout undo deployment/bridge
kubectl -n starfleet-167-010-02-01 rollout status deployment/bridge
kubectl -n starfleet-167-010-02-01 rollout history deployment/bridge
```

The history now shows revisions 2 and 3; revision 3 is the old template with `docker.io/library/nginx:1.30.8-alpine`.

## Step 5: submit

```sh
astrona submit --watch
astrona submit
```

## Common pitfalls

> [!WARNING]
> - Applying the starting manifest after the scale sets the replicas back to 3. Change the file or use `kubectl scale`.
> - Do not delete the old ReplicaSet. `kubectl rollout undo` needs it to find nginx 1.30.8.
> - `kubectl rollout undo` twice in a row goes back to nginx 1.31.10.
