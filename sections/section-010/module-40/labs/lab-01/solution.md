# Fix A Pod Stuck In CrashLoopBackOff — Solution

You solve this lab with `kubectl get`, `kubectl describe`, `kubectl logs`, `nano` and `kubectl apply`. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing.

## Step 1: look at the Pods

```sh
kubectl -n starfleet-167-010-04-01 get pods
```

Both Pods show `Error` or `CrashLoopBackOff`, and `RESTARTS` grows.

## Step 2: find the cause (check `command-fixed`)

Use a Pod name from your own list:

```sh
kubectl -n starfleet-167-010-04-01 describe pod probe-5d8c7b9f4-abcde
kubectl -n starfleet-167-010-04-01 logs probe-5d8c7b9f4-abcde
```

The container ends with exit code 1, and the log says:

```text
nginx: [emerg] unexpected end of parameter, expecting ";" in command line
```

Open the manifest in `nano`:

```sh
nano ~/resources/probe-deployment.yaml
```

Add the missing `;` to the command:

```yaml
        command: ["nginx", "-g", "daemon off;"]
```

Removing the `command` line works too: the image starts nginx the same way by default.

## Step 3: fix the readiness probe (check `probe-fixed`)

nginx listens on port 80, the `containerPort`. In the same file, change the probe port:

```yaml
        readinessProbe:
          httpGet:
            path: /
            port: 80
```

Save with Ctrl+O and Enter, and leave with Ctrl+X.

## Step 4: roll out (check `rollout-healthy`)

```sh
kubectl apply -f ~/resources/probe-deployment.yaml
kubectl -n starfleet-167-010-04-01 rollout status deployment/probe
kubectl -n starfleet-167-010-04-01 get pods
```

The new Pods show `READY 1/1` and `RESTARTS 0`.

## Step 5: submit

```sh
astrona submit --watch
astrona submit
```

## Common pitfalls

> [!WARNING]
> - Deleting the crashing Pods does not help: the Deployment creates new ones from the same broken template.
> - Fixing only the command leaves the Pods running but not ready, because the probe still checks port 8080.
> - Use `kubectl apply` on the Deployment. Editing a Pod does not change the template.
