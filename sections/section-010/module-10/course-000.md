# Pods

Every container Kubernetes runs lives inside a Pod. Deployments, Jobs and DaemonSets all create Pods in the end, so the Pod is the first workload object to understand well. If you know how a Pod starts, which phases it goes through and what its containers share, you can read the state of any workload in the cluster.

This module starts from the pods you know from Podman, shows how a Kubernetes Pod moves through its phases, and ends with a Pod that runs two containers side by side.

**KCNA link:** Kubernetes Fundamentals — Containerization

## What you will learn

After this module, you can:

- explain what a Kubernetes Pod is and how it compares to a Podman pod;
- write a Pod manifest and create the Pod with `kubectl apply`;
- read the phase of a Pod and the state of each of its containers;
- run a Pod with two containers that talk to each other over `localhost`.

## How the module is laid out

**From Podman Pods To Kubernetes Pods** explains what a Pod is and creates the first one from a manifest. **The Pod Lifecycle** follows Pods through the phases `Pending`, `Running`, `Succeeded` and `Failed`. **Multi-Container Pods** puts a helper container next to the main one. A graded lab follows that part, and a knowledge check closes the module.

## Before you start

You should know how to run a container from an image, from [Docker Fundamentals: Running Containers](https://github.com/astrona-io/ATS138). The first part builds on the pods you made in [Podman Fundamentals: Networking And Pods](https://github.com/astrona-io/ATS146). The manifests are YAML maps and lists, from [YAML & Config Fundamentals: YAML Syntax](https://github.com/astrona-io/ATS161). You should be able to use `kubectl get`, `kubectl describe` and `kubectl apply -f`.

## Your playground

Your playground is a kind cluster with one control plane node and one worker node, and an empty namespace called `starfleet`. You create every Pod yourself while you read.

Start your playground now and keep it running while you read:

<!-- astrona:playground -->
