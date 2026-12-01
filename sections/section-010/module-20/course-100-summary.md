# Summary

A Deployment holds a Pod template and a number of replicas. It does not create Pods itself: it creates a ReplicaSet for each version of the template, and the ReplicaSet keeps the right number of Pods running. `kubectl scale` and the `replicas` field change the number of Pods without a new ReplicaSet. Keep the manifest in step, or the next `kubectl apply` undoes a scale.

A change to the template, such as a new image, starts a rolling update. The Deployment scales a new ReplicaSet up and the old one down, a few Pods at a time. `maxSurge` sets how many extra Pods may run, and `maxUnavailable` how many may be missing; both default to 25%. `kubectl rollout status` follows the rollout and fails when it does not finish in time.

Every rollout is a revision. `kubectl rollout history` lists them, with the annotation `kubernetes.io/change-cause` as the reason. `kubectl rollout undo` scales an older ReplicaSet up again under a new revision number, and `--to-revision` picks a specific one. The rollback changes only the cluster, so fix the manifest as well.

Key facts to remember:

- Deployment, then ReplicaSet (one per template), then Pods.
- Only a template change is a rollout; scaling is not.
- `kubectl rollout status | history | undo [--to-revision=N]`.
- Old ReplicaSets stay at zero replicas as the way back; `revisionHistoryLimit` defaults to 10.

<!-- astrona:playground:destroy -->
