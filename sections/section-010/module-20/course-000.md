# Deployments, Rollouts And Rollbacks

A bare Pod runs one copy of your application, and nothing brings it back when it goes away. Real applications run in Deployments. A Deployment keeps the number of Pods you ask for, and it replaces them step by step when you ship a new version. When the new version is broken, it takes you back to the old one with one command.

This module scales a Deployment, rolls out a new nginx version, follows the rollout, and rolls back a rollout that went wrong.

**KCNA link:** Kubernetes Fundamentals — Kubernetes Core Concepts

## What you will learn

After this module, you can:

- explain how a Deployment uses ReplicaSets to keep a number of Pods running;
- scale a Deployment with `kubectl scale` and with the `replicas` field of the manifest;
- run a rolling update and follow it with `kubectl rollout status`;
- read the rollout history and go back with `kubectl rollout undo`.

## How the module is laid out

**Scaling And ReplicaSets** creates a Deployment and changes its number of Pods. **Rolling Updates** ships a new image and shows how old and new Pods trade places. **Rollout History And Rollback** breaks a rollout on purpose and undoes it. A graded lab follows that part, and a knowledge check closes the module.

## Before you start

You should know how a Deployment, its ReplicaSet and its Pods are chained, and how to apply and compare a manifest with `kubectl apply` and `kubectl diff`, from [Kubernetes Fundamentals: Why Kubernetes And Cloud Native](https://github.com/astrona-io/ATS164). An image tag such as `1.31.10-alpine` names one version of an image, from [Docker Fundamentals: Images and Registries](https://github.com/astrona-io/ATS137). The manifests are YAML maps and lists, from [YAML & Config Fundamentals: YAML Syntax](https://github.com/astrona-io/ATS161), and you edit them with `nano`, from [Linux Fundamentals: Files And The Filesystem](https://github.com/astrona-io/ATS149). The Pods from the module Pods are the building blocks here.

## Your playground

Your playground is a kind cluster with one control plane node and one worker node, and an empty namespace called `starfleet`. Both nginx versions of this module are already loaded on the nodes.

Start your playground now and keep it running while you read:

<!-- astrona:playground -->
