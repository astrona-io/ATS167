# CronJobs

A CronJob creates a Job on a schedule, the way cron starts a command on a Linux machine. Each run is an ordinary Job, with its own Pods and logs.

## The schedule

The `schedule` field takes the five fields of cron:

```text
┌───────────── minute (0-59)
│ ┌─────────── hour (0-23)
│ │ ┌───────── day of the month (1-31)
│ │ │ ┌─────── month (1-12)
│ │ │ │ ┌───── day of the week (0-6, Sunday is 0)
│ │ │ │ │
* * * * *
```

Some examples:

| Schedule | Runs |
|---|---|
| `*/1 * * * *` or `* * * * *` | every minute |
| `*/15 * * * *` | every 15 minutes |
| `0 2 * * *` | every day at 02:00 |
| `0 0 1 1 *` | once a year, on 1 January at 00:00 |

The times are in the time zone of the kube-controller-manager, UTC in your playground, unless you set the field `timeZone`, such as `timeZone: Europe/Copenhagen`.

## Write a CronJob

Open `beacon-cronjob.yaml` in `nano` and add this:

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: beacon
  namespace: starfleet
spec:
  schedule: "*/1 * * * *"
  successfulJobsHistoryLimit: 3
  failedJobsHistoryLimit: 1
  jobTemplate:
    spec:
      template:
        spec:
          restartPolicy: OnFailure
          containers:
          - name: signal
            image: docker.io/library/busybox:1.37.0
            command: ["sh", "-c", "date; echo beacon signal sent"]
```

`jobTemplate` is a whole Job spec. The two history limits decide how many finished Jobs the CronJob keeps; 3 and 1 are the defaults. Quote the schedule: a bare `*` at the start of a YAML value has a special meaning.

```sh
kubectl apply -f beacon-cronjob.yaml
kubectl -n starfleet get cronjob beacon
```

```text
cronjob.batch/beacon created
NAME     SCHEDULE      TIMEZONE   SUSPEND   ACTIVE   LAST SCHEDULE   AGE
beacon   */1 * * * *   <none>     False     0        <none>          0s
```

`LAST SCHEDULE` is `<none>`: nothing has run yet.

## Check the runs

Wait two minutes, then look again:

```sh
kubectl -n starfleet get cronjob beacon
kubectl -n starfleet get jobs
kubectl -n starfleet get pods
```

```text
NAME     SCHEDULE      TIMEZONE   SUSPEND   ACTIVE   LAST SCHEDULE   AGE
beacon   */1 * * * *   <none>     False     0        21s             2m20s
NAME              STATUS     COMPLETIONS   DURATION   AGE
beacon-29935460   Complete   1/1           3s         81s
beacon-29935461   Complete   1/1           4s         21s
NAME                    READY   STATUS      RESTARTS   AGE
beacon-29935460-clk99   0/1     Completed   0          81s
beacon-29935461-6wzcq   0/1     Completed   0          21s
```

Each run is a Job named after the CronJob plus a number: the scheduled time in minutes since 1 January 1970. Read the output of the newest run:

```sh
kubectl -n starfleet logs job/beacon-29935461
```

```text
Tue Dec  1 12:21:00 UTC 2026
beacon signal sent
```

The events of the CronJob show each run and its result. Scroll to `Events`:

```sh
kubectl -n starfleet describe cronjob beacon
```

```text
Events:
  Type    Reason            Age   From                Message
  ----    ------            ----  ----                -------
  Normal  SuccessfulCreate  81s   cronjob-controller  Created job beacon-29935460
  Normal  SawCompletedJob   78s   cronjob-controller  Saw completed job: beacon-29935460, condition: Complete
  Normal  SuccessfulCreate  21s   cronjob-controller  Created job beacon-29935461
  Normal  SawCompletedJob   17s   cronjob-controller  Saw completed job: beacon-29935461, condition: Complete
```

## Run it now, or pause it

To test a CronJob without waiting for its schedule, create a Job from its template:

```sh
kubectl -n starfleet create job beacon-manual --from=cronjob/beacon
kubectl -n starfleet wait --for=condition=Complete job/beacon-manual --timeout=60s
kubectl -n starfleet get jobs -o 'custom-columns=NAME:.metadata.name,OWNER:.metadata.ownerReferences[0].name,SUCCEEDED:.status.succeeded'
```

```text
job.batch/beacon-manual created
job.batch/beacon-manual condition met
NAME              OWNER    SUCCEEDED
beacon-29935460   beacon   1
beacon-29935461   beacon   1
beacon-manual     beacon   1
```

All three Jobs belong to the CronJob `beacon`. To pause the schedule without deleting anything, set `suspend`:

```sh
kubectl -n starfleet patch cronjob beacon -p '{"spec":{"suspend":true}}'
kubectl -n starfleet get cronjob beacon
```

```text
cronjob.batch/beacon patched
NAME     SCHEDULE      TIMEZONE   SUSPEND   ACTIVE   LAST SCHEDULE   AGE
beacon   */1 * * * *   <none>     True      0        31s             2m30s
```

## Clean up

Deleting the CronJob deletes the Jobs it owns, and their Pods:

```sh
kubectl delete -f beacon-cronjob.yaml
kubectl -n starfleet get jobs,pods
```

```text
cronjob.batch "beacon" deleted from starfleet namespace
No resources found in starfleet namespace.
```

## Common pitfalls

> [!WARNING]
> - An unquoted `*/1 * * * *` breaks the YAML. Put the schedule in quotes.
> - The schedule is in UTC unless `timeZone` is set. `0 2 * * *` runs at 02:00 UTC, which may be another hour where you are.
> - Old Jobs disappear when the history limit is reached. Read the logs of a run before it is removed, or raise the limit.
