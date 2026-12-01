---
title: How Undo Finds The Old Version
order: 1
summary: Why the rollout creates a second ReplicaSet and how rollout undo reuses the first one.
---

# How Undo Finds The Old Version

A Deployment creates one ReplicaSet for each version of its Pod template. Scaling changes only the number of replicas, so it keeps the same ReplicaSet. `kubectl set image` changes the template, so the Deployment creates a second ReplicaSet with nginx 1.31.10, scales it up and scales the first one down to zero. The revision annotation on the Deployment goes from 1 to 2.

`kubectl rollout undo` copies the Pod template of the previous revision back into the Deployment. The template matches the first ReplicaSet again, so the Deployment scales that ReplicaSet up instead of making a new one, and gives it the next revision number, 3. The checks read that revision number and the image of the template.
