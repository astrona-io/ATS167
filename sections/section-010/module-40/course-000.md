# Health Checks And Resources

A container can run and still be broken: nginx may hang, an application may still be loading its data, or a process may use all the memory of the node. Kubernetes cannot guess any of that. You tell it how to check a container's health, and how much CPU and memory the container needs, and it acts on what you told it.

This module adds liveness and readiness probes and resource requests and limits, repairs a Pod stuck in `CrashLoopBackOff`, and ends with a first look at StatefulSets, the workload for applications that keep data.

**KCNA link:** Container Orchestration — Troubleshooting

## What you will learn

After this module, you can:

- add a liveness probe and a readiness probe, and tell what each failure does;
- set CPU and memory requests and limits, and read the QoS class and an `OOMKilled` state;
- find the cause of `CrashLoopBackOff` with `kubectl get`, `kubectl describe` and `kubectl logs`, and fix it;
- explain what a StatefulSet gives a Pod that a Deployment does not.

## How the module is laid out

**Liveness And Readiness Probes** makes Kubernetes check a container. **Requests And Limits** tells the scheduler and the kubelet what a container needs. **CrashLoopBackOff** reads and repairs a container that keeps crashing. A graded lab follows that part. **A First Look At StatefulSets** shows Pods with stable names and their own storage. A knowledge check closes the module.

## Before you start

You should know how a Deployment rolls out a new Pod template, from the module Deployments, Rollouts And Rollbacks. A probe makes an HTTP request or opens a port, from [Networking Fundamentals: Ports, TCP And UDP](https://github.com/astrona-io/ATS156) and [Networking Fundamentals: HTTP, Load Balancing And Troubleshooting](https://github.com/astrona-io/ATS159). Exit codes and signals, such as the code 137 of a killed process, come from [Linux Fundamentals: Processes And Services](https://github.com/astrona-io/ATS152). Volumes that outlive a container come from [Docker Fundamentals: Keeping Data](https://github.com/astrona-io/ATS139).

## Your playground

Your playground is a kind cluster with one control plane node and one worker node, and an empty namespace called `starfleet`. Its default StorageClass `standard` creates volumes on the node for the StatefulSet part.

Start your playground now and keep it running while you read:

<!-- astrona:playground -->
