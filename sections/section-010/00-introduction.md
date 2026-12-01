# Workloads

A container image on its own does nothing. Kubernetes runs it when you describe a workload: a Pod, or an object that creates and manages Pods for you. Choosing the right workload object, and giving it the right health checks and resources, decides whether your application keeps running when something goes wrong.

The section starts with the Pod. You learn how a Kubernetes Pod compares to a Podman pod, which phases a Pod goes through, and why some Pods hold a helper container next to the main one.

Next, you work with Deployments. A Deployment scales your Pods, replaces them in a rolling update when you change the image, and lets you go back to the previous version when the new one is broken.

Then you meet the workloads for other jobs: Jobs for tasks that run to completion, CronJobs for tasks on a schedule, and DaemonSets for one Pod on every node.

Last, you make workloads robust. Liveness and readiness probes tell Kubernetes when to restart a container and when to send it traffic, and requests and limits tell it how much CPU and memory a container needs. You also repair a Pod in `CrashLoopBackOff` and take a first look at StatefulSets.

## What you will learn

When you finish this section, you will be able to:

- Explain what a Pod is, read its phase and container states, and run a Pod with two containers that share `localhost`.
- Scale a Deployment, run a rolling update, follow it with `kubectl rollout status` and undo it with `kubectl rollout undo`.
- Tell when to use a Deployment, a Job, a CronJob or a DaemonSet, and check the runs of a CronJob.
- Add liveness and readiness probes and resource requests and limits to a container.
- Find the cause of `CrashLoopBackOff` with `kubectl describe` and `kubectl logs --previous`, and fix it.
- Explain what a StatefulSet adds over a Deployment.
