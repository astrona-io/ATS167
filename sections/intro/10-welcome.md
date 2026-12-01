# Welcome To The Course

Welcome, and thank you for joining. This course is about one question: how do you tell Kubernetes what to run, and how does Kubernetes keep it running? You will start Pods, roll out a new version of an application and roll it back, schedule tasks, and repair a Pod that keeps crashing, all on a real cluster on your own machine.

This page tells you who the course is for, what you will be able to do, and how the course works. Read it once before you start. It takes about five minutes.

## Who this course is for

This course is for people who are new to Kubernetes and have finished the first courses of the track. You should know what a container and an image are, and you should be able to read a YAML manifest and run `kubectl get`, `kubectl describe` and `kubectl apply`. The course explains every new term the first time it appears.

The course is part of the Kubernetes Fundamentals track of Astrona.io, and it is worth 25% of the track. The track has no exam of its own. It follows the curriculum of the Kubernetes and Cloud Native Associate (KCNA) exam from the Cloud Native Computing Foundation (CNCF) and the Linux Foundation, so it is also a good preparation if you plan to take that exam later. Each module names the part of the KCNA curriculum it covers.

## What you will be able to do

When you finish, you will be able to:

- Explain what a Pod is, follow it through its phases, and run a Pod with two containers that talk over `localhost`.
- Scale a Deployment, roll out a new image version, watch the rollout and roll it back.
- Choose between a Deployment, a Job, a CronJob and a DaemonSet for a workload, and check the runs of a CronJob.
- Add liveness and readiness probes and resource requests and limits to a container.
- Find out why a Pod is in `CrashLoopBackOff` and fix it.
- Say when a StatefulSet is the better choice than a Deployment.

## Words you will see

A few words come back on almost every page. The course uses the real Kubernetes terms, because these are the words you meet in the documentation, in the logs and in `kubectl` output.

- **Pod:** the smallest unit Kubernetes runs. A Pod holds one or more containers that share a network address.
- **Workload:** an application or task running on Kubernetes, and the objects that describe it.
- **Controller:** a loop inside the cluster that keeps the current state equal to the desired state.
- **Deployment:** a controller object that keeps a number of identical Pods running and replaces them in a rolling update.
- **ReplicaSet:** the object a Deployment uses to keep one version of its Pods at the wanted count.
- **Job:** an object that runs Pods until a task has finished successfully.
- **Probe:** a check the kubelet runs against a container to see whether it is alive or ready.
- **kubectl:** the Kubernetes command-line tool. It sends your requests to the cluster.

Each module defines the other terms it needs when they first appear.

## The example application

Every example and lab uses the same small set of names, so you can focus on Kubernetes and not on a new application each time. The workloads have short names: `bridge`, `scout`, `shuttle`, `probe` and `beacon`. Most of them run in a namespace called `starfleet`.

The names have no technical meaning. They are just easy to tell apart in a command or a log line. In a lab, the namespace names get a number at the end, for example `starfleet-167-010-02-01`, so that each lab has its own namespace and labs never get in each other's way.

## How the course is laid out

The course is one section with several modules, and each module covers one topic. A module has four kinds of pages. The landing page lists the goals, what you should know first and the order of the parts. The parts do the real teaching, one idea per part. A graded lab comes right after the part it practises. The summary page closes the module and repeats the key ideas.

Every module comes with a playground. A playground is a private, ungraded practice environment that runs on your machine. Here it is a kind cluster: kind (Kubernetes in Docker) is a tool that runs each Kubernetes node as a container, and a cluster starts in about a minute. You use the playground to follow the hands-on steps in the parts. Labs run in their own separate cluster, so you can try things in the playground without any risk to your lab score.

## How to read a page

Each part reads like a short chapter of a book. It opens with the problem it solves, explains how Kubernetes works, and then shows it on the playground. You run each command yourself and compare your output with the output on the page. Names that Kubernetes makes up, such as the random end of a pod name, and ages such as `15s` are different on your screen.

Each part ends with a "Common pitfalls" box. It lists the mistakes people make most often with that topic. Read it carefully, because many problems in real clusters come from exactly these details.

When you reach a lab, try to solve the task on your own first. The task tells you what the result must look like, and the platform checks your cluster when you submit. Open the solution only when you are done or truly stuck.

Ready? The next page shows you how to set up your machine for the course.
