---
title: Common Mistakes
order: 2
summary: The mistakes that keep the three checks from passing.
---

# Common Mistakes

## The schedule is every hour

`* */1 * * *` and `1 * * * *` do not run every minute. The first field is the minute: use `*/1 * * * *` or `* * * * *`.

## The run was started by hand

`kubectl create job --from=cronjob/beacon` is handy to test the template, but the task asks for a run that the schedule started.

## The ConfigMap names a Pod

`kubectl get pods` shows names such as `beacon-29935461-6wzcq`. The Job name is the part without the last suffix, as `kubectl get jobs` shows it.
