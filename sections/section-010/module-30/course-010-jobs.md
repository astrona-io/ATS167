# Jobs

A Job runs Pods until a number of them have finished with success. Then it stops. Use a Job for work with an end: a migration, a backup, a batch of files to process.

## Three workloads, three goals

| Object | Goal | A Pod that exits with code 0 |
|---|---|---|
| Deployment | keep N Pods running | is restarted |
| Job | reach N successful completions | counts as done |
| DaemonSet | run one Pod on each node | is restarted |

![Diagram: a Deployment keeps Pods running, a Job runs Pods until they finish, a DaemonSet puts one Pod on each node](images/workload-kinds.svg)

## Write a Job

Open `survey-job.yaml` in `nano` and add this:

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: survey
  namespace: starfleet
spec:
  completions: 3
  parallelism: 2
  backoffLimit: 2
  template:
    spec:
      restartPolicy: Never
      containers:
      - name: scan
        image: docker.io/library/busybox:1.37.0
        command: ["sh", "-c", "echo scanning sector; sleep 5; echo sector clear"]
```

The Job fields:

- `completions`: how many Pods must succeed. The default is 1.
- `parallelism`: how many Pods may run at the same time. The default is 1.
- `backoffLimit`: how many failed Pods the Job accepts before it gives up. The default is 6.
- `restartPolicy`: a Job needs `Never` or `OnFailure`. The default `Always` of a Pod is not allowed, because it would never let a Pod finish.

Apply it and look right away:

```sh
kubectl apply -f survey-job.yaml
kubectl -n starfleet get job survey
kubectl -n starfleet get pods
```

```text
job.batch/survey created
NAME     STATUS    COMPLETIONS   DURATION   AGE
survey   Running   0/3           2s         2s
NAME           READY   STATUS    RESTARTS   AGE
survey-469s5   1/1     Running   0          2s
survey-qfw2w   1/1     Running   0          2s
```

Two Pods run, as `parallelism: 2` allows. Wait for the Job to finish:

```sh
kubectl -n starfleet wait --for=condition=Complete job/survey --timeout=120s
kubectl -n starfleet get job survey
kubectl -n starfleet get pods
```

```text
job.batch/survey condition met
NAME     STATUS     COMPLETIONS   DURATION   AGE
survey   Complete   3/3           17s        17s
NAME           READY   STATUS      RESTARTS   AGE
survey-469s5   0/1     Completed   0          17s
survey-nbtr8   0/1     Completed   0          8s
survey-qfw2w   0/1     Completed   0          17s
```

The third Pod started when the first two had finished. The Pods stay in `Completed`, so you can still read their logs:

```sh
kubectl -n starfleet logs job/survey
```

```text
Found 3 pods, using pod/survey-469s5
scanning sector
sector clear
```

The events of the Job list each Pod it created. Scroll to `Events`:

```sh
kubectl -n starfleet describe job survey
```

```text
Events:
  Type    Reason            Age   From            Message
  ----    ------            ----  ----            -------
  Normal  SuccessfulCreate  17s   job-controller  Created pod: survey-qfw2w
  Normal  SuccessfulCreate  17s   job-controller  Created pod: survey-469s5
  Normal  SuccessfulCreate  8s    job-controller  Created pod: survey-nbtr8
  Normal  Completed         0s    job-controller  Job completed
```

## A Job that fails

Open `misfire-job.yaml` in `nano` and add a Job whose command always fails:

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: misfire
  namespace: starfleet
spec:
  backoffLimit: 1
  template:
    spec:
      restartPolicy: Never
      containers:
      - name: misfire
        image: docker.io/library/busybox:1.37.0
        command: ["sh", "-c", "echo engine check failed; exit 1"]
```

Apply it and wait for the `Failed` condition:

```sh
kubectl apply -f misfire-job.yaml
kubectl -n starfleet wait --for=condition=Failed job/misfire --timeout=180s
kubectl -n starfleet get job misfire
kubectl -n starfleet get pods -l job-name=misfire
```

```text
job.batch/misfire created
job.batch/misfire condition met
NAME      STATUS   COMPLETIONS   DURATION   AGE
misfire   Failed   0/1           14s        14s
NAME            READY   STATUS   RESTARTS   AGE
misfire-lvdp8   0/1     Error    0          14s
misfire-z976w   0/1     Error    0          3s
```

The first Pod failed, the Job tried once more, as `backoffLimit: 1` allows, and then gave up. The Job controller adds the label `job-name` to its Pods, which is how the second command finds them. The events give the reason:

```sh
kubectl -n starfleet describe job misfire
```

```text
Events:
  Type     Reason                Age   From            Message
  ----     ------                ----  ----            -------
  Normal   SuccessfulCreate      14s   job-controller  Created pod: misfire-lvdp8
  Normal   SuccessfulCreate      3s    job-controller  Created pod: misfire-z976w
  Warning  BackoffLimitExceeded  0s    job-controller  Job has reached the specified backoff limit
```

The output of both describe commands is shortened to the events. `kubectl logs` on one of the `Error` Pods shows `engine check failed`.

## Clean up

A finished Job and its Pods stay until you delete them. Deleting a Job deletes its Pods:

```sh
kubectl -n starfleet delete job misfire survey
```

```text
job.batch "misfire" deleted from starfleet namespace
job.batch "survey" deleted from starfleet namespace
```

The field `ttlSecondsAfterFinished` makes Kubernetes delete a finished Job by itself after that many seconds.

## Common pitfalls

> [!WARNING]
> - A Job with `restartPolicy: Always` is rejected. Use `Never` or `OnFailure`.
> - With `OnFailure`, the kubelet restarts the failed container in the same Pod, so the `RESTARTS` column grows instead of new Pods appearing.
> - Most of a Job's spec cannot change after it is created. Delete the Job and create it again to run new work.
