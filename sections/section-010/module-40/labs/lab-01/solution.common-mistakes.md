---
title: Common Mistakes
order: 2
summary: The mistakes that keep the three checks from passing.
---

# Common Mistakes

## The probe points at the Service port or a named port that does not exist

The probe runs against the container itself, so it needs the port nginx listens on inside the container: 80. A named port works only when `ports` gives that name to port 80.

## Only one fault was fixed

After the command fix, the Pods run but are not ready. After only the probe fix, they still crash. Both are needed for the rollout to finish.

## The Pods were edited instead of the Deployment

`kubectl edit pod` cannot change the command of a running container, and a deleted Pod comes back from the old template. Change the Deployment.
