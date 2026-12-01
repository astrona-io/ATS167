---
title: Common Mistakes
order: 2
summary: The mistakes that keep the three checks from passing.
---

# Common Mistakes

## The scale is lost

`kubectl apply -f ~/resources/bridge-deployment.yaml` with the unchanged file sets `replicas` back to 3. Either do not apply the old file, or change `replicas` to 4 in it first.

## The rollout never finished

The `rolled-out` check needs a ReplicaSet with nginx 1.31.10. A typo in the image tag creates a ReplicaSet whose Pods show `ErrImagePull`. Use the exact image from the task, then roll back from there.

## Undo ran twice

Each `kubectl rollout undo` without `--to-revision` goes back one revision. The second undo returns to nginx 1.31.10. Run `kubectl rollout undo deployment/bridge` once more, or use `--to-revision` with the revision of nginx 1.30.8 from `kubectl rollout history`.
