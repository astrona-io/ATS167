# Schedule A CronJob And Check Its Runs — Solution

You solve this lab with `nano`, `kubectl apply`, `kubectl get` and `kubectl create configmap`. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing.

## Step 1: look at the starting state

```sh
kubectl -n starfleet-167-010-03-01 get cronjob beacon
kubectl -n starfleet-167-010-03-01 get jobs
```

The schedule is `0 0 1 1 *`, and no Job exists.

## Step 2: run every minute (check `cronjob-schedule`)

Open the manifest in `nano`:

```sh
nano ~/resources/beacon-cronjob.yaml
```

Change the schedule line, keeping the quotes:

```yaml
  schedule: "*/1 * * * *"
```

Save with Ctrl+O and Enter, leave with Ctrl+X, and apply:

```sh
kubectl apply -f ~/resources/beacon-cronjob.yaml
kubectl -n starfleet-167-010-03-01 get cronjob beacon
```

## Step 3: wait for a successful run (check `successful-run`)

The next run starts at the beginning of the next minute. Watch the Jobs, and stop the watch with Ctrl+C once one shows `Complete`:

```sh
kubectl -n starfleet-167-010-03-01 get jobs -w
```

Read its output, with the Job name from your own list:

```sh
kubectl -n starfleet-167-010-03-01 logs job/beacon-29935461
```

## Step 4: record the run (check `run-recorded`)

```sh
kubectl -n starfleet-167-010-03-01 create configmap beacon-report --from-literal=job=beacon-29935461
```

Use the name of your own successful Job.

## Step 5: submit

```sh
astrona submit --watch
astrona submit
```

## Common pitfalls

> [!WARNING]
> - An unquoted schedule starting with `*` is not valid YAML. Keep the quotes.
> - `kubectl create job --from=cronjob/beacon` runs the template now, but it is a manual run, not a scheduled one.
> - The ConfigMap needs the exact Job name, such as `beacon-29935461`, not the Pod name with its extra suffix.
