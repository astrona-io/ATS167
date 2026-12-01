# Rolling Updates

You ship a new version by changing the image in the Pod template. The Deployment does not stop all old Pods at once. It starts new Pods and stops old ones a few at a time, so the application keeps serving during the change. This is a rolling update.

## Change the image

Open `bridge-deployment.yaml` in `nano` and change the image to the newer nginx:

```yaml
        image: docker.io/library/nginx:1.31.10-alpine
```

Compare the file with the cluster first. The output is shortened to the changed lines:

```sh
kubectl diff -f bridge-deployment.yaml
```

```text
-  generation: 2
+  generation: 3
-      - image: docker.io/library/nginx:1.30.8-alpine
+      - image: docker.io/library/nginx:1.31.10-alpine
```

Only the image changes, because the file already says `replicas: 5`. Apply it and follow the rollout:

```sh
kubectl apply -f bridge-deployment.yaml
kubectl -n starfleet rollout status deployment/bridge
```

```text
deployment.apps/bridge configured
Waiting for deployment spec update to be observed...
Waiting for deployment "bridge" rollout to finish: 0 out of 5 new replicas have been updated...
Waiting for deployment "bridge" rollout to finish: 2 out of 5 new replicas have been updated...
Waiting for deployment "bridge" rollout to finish: 3 out of 5 new replicas have been updated...
Waiting for deployment "bridge" rollout to finish: 4 out of 5 new replicas have been updated...
Waiting for deployment "bridge" rollout to finish: 1 old replicas are pending termination...
deployment "bridge" successfully rolled out
```

The output is shortened: repeated lines are left out.

## Two ReplicaSets trade places

A new template means a new ReplicaSet. List both, with the wide output that shows the image:

```sh
kubectl -n starfleet get replicasets -o wide
```

```text
NAME                DESIRED   CURRENT   READY   AGE   CONTAINERS   IMAGES                                   SELECTOR
bridge-7c4d55dc6b   5         5         5       3s    web          docker.io/library/nginx:1.31.10-alpine   app=bridge,pod-template-hash=7c4d55dc6b
bridge-7cb6bf8946   0         0         0       12s   web          docker.io/library/nginx:1.30.8-alpine    app=bridge,pod-template-hash=7cb6bf8946
```

The new ReplicaSet `bridge-7c4d55dc6b` runs five Pods with nginx 1.31.10. The old one is scaled to zero, but it stays: it is the way back.

![Diagram: during a rolling update, the Deployment scales the new ReplicaSet up and the old ReplicaSet down, a few Pods at a time](images/rolling-update.svg)

The events of the Deployment show each step. Scroll to `Events` in the describe output:

```sh
kubectl -n starfleet describe deployment bridge
```

```text
Events:
  Type    Reason             Age   From                   Message
  ----    ------             ----  ----                   -------
  Normal  ScalingReplicaSet  12s   deployment-controller  Scaled up replica set bridge-7cb6bf8946 from 0 to 3
  Normal  ScalingReplicaSet  11s   deployment-controller  Scaled up replica set bridge-7cb6bf8946 from 3 to 5
  Normal  ScalingReplicaSet  3s    deployment-controller  Scaled up replica set bridge-7c4d55dc6b from 0 to 2
  Normal  ScalingReplicaSet  3s    deployment-controller  Scaled down replica set bridge-7cb6bf8946 from 5 to 4
  Normal  ScalingReplicaSet  3s    deployment-controller  Scaled up replica set bridge-7c4d55dc6b from 2 to 3
  Normal  ScalingReplicaSet  1s    deployment-controller  Scaled down replica set bridge-7cb6bf8946 from 4 to 3
  Normal  ScalingReplicaSet  1s    deployment-controller  Scaled up replica set bridge-7c4d55dc6b from 3 to 4
  Normal  ScalingReplicaSet  1s    deployment-controller  Scaled down replica set bridge-7cb6bf8946 from 3 to 1
  Normal  ScalingReplicaSet  1s    deployment-controller  Scaled up replica set bridge-7c4d55dc6b from 4 to 5
  Normal  ScalingReplicaSet  0s    deployment-controller  (combined from similar events): Scaled down replica set bridge-7cb6bf8946 from 1 to 0
```

The output is shortened to the events. The new ReplicaSet grows while the old one shrinks.

## How fast the rollout goes

The same describe output, near the top, shows the strategy:

```text
StrategyType:           RollingUpdate
RollingUpdateStrategy:  25% max unavailable, 25% max surge
```

Two settings in `spec.strategy.rollingUpdate` control the pace:

- `maxSurge`: how many Pods may run above `replicas` during the update. 25% of 5 rounds up to 2, so up to 7 Pods run at once.
- `maxUnavailable`: how many Pods may be missing below `replicas`. 25% of 5 rounds down to 1, so at least 4 Pods serve at all times.

That is why the first event scales the new ReplicaSet from 0 to 2. The other strategy, `type: Recreate`, stops all old Pods before it starts new ones. It causes a short outage, and fits an application that cannot run two versions at once.

## Common pitfalls

> [!WARNING]
> - A change to `replicas` alone is not a rollout. Only a change to the Pod template, such as the image, creates a new ReplicaSet.
> - Do not delete the old ReplicaSets by hand. They are the history that `kubectl rollout undo` needs.
> - Pin an exact image tag. A tag such as `latest` can point to a new image without any change in the manifest, so no rollout happens.
