# Summary

Kubernetes has a workload object for each kind of work. A Deployment keeps Pods running. A Job runs Pods until a number of them finish with success: `completions` sets how many, `parallelism` how many at once, and `backoffLimit` how many failures it accepts before the Job is `Failed`. A Job's Pods need `restartPolicy: Never` or `OnFailure`, and they stay in `Completed` so you can read their logs.

A CronJob creates a Job on a schedule written in the five fields of cron, in UTC unless `timeZone` is set. Each run is a Job named after the CronJob plus the scheduled minute, and the history limits decide how many finished Jobs stay. `kubectl create job --from=cronjob/<name>` runs it now, and `suspend: true` pauses it.

A DaemonSet runs one Pod on each node that matches. It has no `replicas`; the nodes decide the count. Taints keep it off nodes such as the control plane unless the Pod template has a matching toleration, and a `nodeSelector` limits it to labelled nodes.

Key facts to remember:

- Always-on: Deployment. Run to completion: Job. On a schedule: CronJob. One per node: DaemonSet.
- Job: `completions`, `parallelism`, `backoffLimit`, `restartPolicy: Never | OnFailure`.
- CronJob: quoted `schedule`, `jobTemplate`, `successfulJobsHistoryLimit` (3), `failedJobsHistoryLimit` (1), `suspend`.
- DaemonSet: one Pod per matching node; tolerations and `nodeSelector` choose the nodes.

<!-- astrona:playground:destroy -->
