---
title: How A CronJob Names Its Runs
order: 1
summary: How the CronJob controller turns the schedule into Jobs, and how the checks find a scheduled run.
---

# How A CronJob Names Its Runs

The CronJob controller checks every CronJob regularly. When a scheduled minute has passed, it creates a Job from `jobTemplate` and names it after the CronJob plus the scheduled time in minutes since 1 January 1970. The Job owns its Pod, and the CronJob owns the Job, through `ownerReferences`.

When the Job completes, the CronJob records the time in `status.lastSuccessfulTime`. The checks read that field and the Jobs that `beacon` owns. A Job made with `kubectl create job --from=cronjob/beacon` is owned by `beacon` too, but it carries the annotation `cronjob.kubernetes.io/instantiate: manual`, so the checks skip it.

The CronJob keeps three successful Jobs by default. If the Job you recorded is already gone, the check accepts its name when the scheduled minute lies between the creation of `beacon` and its last successful run.
