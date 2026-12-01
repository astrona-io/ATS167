# Jobs, CronJobs And DaemonSets

A Deployment keeps Pods running forever. Not every workload works that way. A database backup should run, finish and stop. A report should run every night. A log collector should run once on every node, no matter how many nodes there are. Kubernetes has a workload object for each of these: the Job, the CronJob and the DaemonSet.

This module runs a Job to completion, schedules a CronJob and checks its runs, and places one Pod on every node with a DaemonSet.

**KCNA link:** Kubernetes Fundamentals — Scheduling

## What you will learn

After this module, you can:

- tell run-to-completion, always-on and one-per-node workloads apart, and pick the object for each;
- run a Job with several completions and read why a Job failed;
- schedule a CronJob with a cron expression and check the Jobs it created;
- run a DaemonSet and explain why it skips the control plane node.

## How the module is laid out

**Jobs** runs Pods that finish. **CronJobs** starts Jobs on a schedule. A graded lab follows that part. **DaemonSets** places one Pod on each node. A knowledge check closes the module.

## Before you start

You should know how a Deployment keeps Pods running and what a Pod phase is, from the modules Pods and Deployments, Rollouts And Rollbacks. A finished Pod is a finished process with an exit code, from [Linux Fundamentals: Processes And Services](https://github.com/astrona-io/ATS152); the cron schedule format of CronJobs is explained here. A container writes its output to standard output, as in [Linux Fundamentals: Text, Pipes And The Environment](https://github.com/astrona-io/ATS151). Nodes, taints and the scheduler were introduced in [Kubernetes Fundamentals: Kubernetes Architecture](https://github.com/astrona-io/ATS165).

## Your playground

Your playground is a kind cluster with one control plane node and two worker nodes, and an empty namespace called `starfleet`. The second worker makes the DaemonSet visible: it runs one Pod on each.

Start your playground now and keep it running while you read:

<!-- astrona:playground -->
