# Rollout History And Rollback

Sooner or later a new version is broken. The Deployment keeps old ReplicaSets so you can go back. This part records why each revision was made, ships a broken image, and undoes it.

## Record a change cause

Every rollout gets a revision number. List them:

```sh
kubectl -n starfleet rollout history deployment/bridge
```

```text
deployment.apps/bridge 
REVISION  CHANGE-CAUSE
1         <none>
2         <none>
```

The `CHANGE-CAUSE` column shows the annotation `kubernetes.io/change-cause`. Set it for the current revision:

```sh
kubectl -n starfleet annotate deployment bridge kubernetes.io/change-cause='nginx 1.31.10'
```

```text
deployment.apps/bridge annotated
```

## Ship a broken version

The tag `1.31.99-alpine` does not exist. Set it with `kubectl set image`, which changes the image of one container without a file, and record the cause:

```sh
kubectl -n starfleet set image deployment/bridge web=docker.io/library/nginx:1.31.99-alpine
kubectl -n starfleet annotate deployment bridge kubernetes.io/change-cause='nginx 1.31.99' --overwrite
kubectl -n starfleet rollout status deployment/bridge --timeout=40s
```

```text
deployment.apps/bridge image updated
deployment.apps/bridge annotated
Waiting for deployment spec update to be observed...
Waiting for deployment "bridge" rollout to finish: 3 out of 5 new replicas have been updated...
error: timed out waiting for the condition
```

The rollout is stuck. List the Pods:

```sh
kubectl -n starfleet get pods
```

```text
NAME                      READY   STATUS         RESTARTS   AGE
bridge-585cb74967-9vhtp   0/1     ErrImagePull   0          40s
bridge-585cb74967-bvq78   0/1     ErrImagePull   0          40s
bridge-585cb74967-skxqm   0/1     ErrImagePull   0          40s
bridge-7c4d55dc6b-2hc84   1/1     Running        0          47s
bridge-7c4d55dc6b-d7l8x   1/1     Running        0          47s
bridge-7c4d55dc6b-sf7n9   1/1     Running        0          49s
bridge-7c4d55dc6b-t5zcl   1/1     Running        0          49s
```

The new Pods cannot pull their image. The rolling update protects you: with `maxUnavailable` of 1, the Deployment stopped only one old Pod, and four Pods with nginx 1.31.10 still serve. It waits for new Pods that never become ready.

## Read the history

```sh
kubectl -n starfleet rollout history deployment/bridge
```

```text
deployment.apps/bridge 
REVISION  CHANGE-CAUSE
1         <none>
2         nginx 1.31.10
3         nginx 1.31.99
```

Look at one revision in detail with `--revision`. The output is shortened:

```sh
kubectl -n starfleet rollout history deployment/bridge --revision=2
```

```text
deployment.apps/bridge with revision #2
Pod Template:
  Labels:	app=bridge
	pod-template-hash=7c4d55dc6b
  Annotations:	kubernetes.io/change-cause: nginx 1.31.10
  Containers:
   web:
    Image:	docker.io/library/nginx:1.31.10-alpine
```

## Undo the rollout

`kubectl rollout undo` goes back to the previous revision:

```sh
kubectl -n starfleet rollout undo deployment/bridge
kubectl -n starfleet rollout status deployment/bridge
```

```text
Warning: resource deployments/bridge was previously managed with 'kubectl apply'. Rolling back will not update the kubectl.kubernetes.io/last-applied-configuration annotation, which may cause unexpected behavior on future 'kubectl apply' operations. Consider using 'kubectl apply' with your previous configuration file instead.
deployment.apps/bridge rolled back
Waiting for deployment "bridge" rollout to finish: 4 out of 5 new replicas have been updated...
Waiting for deployment "bridge" rollout to finish: 4 of 5 updated replicas are available...
deployment "bridge" successfully rolled out
```

The output is shortened. The warning matters: the rollback changes the cluster, not your file. Read the history again:

```sh
kubectl -n starfleet rollout history deployment/bridge
```

```text
deployment.apps/bridge 
REVISION  CHANGE-CAUSE
1         <none>
3         nginx 1.31.99
4         nginx 1.31.10
```

Revision 2 is gone and revision 4 is new. An undo is itself a rollout: the Deployment scales the ReplicaSet of revision 2 up again and gives it the next number. No new ReplicaSet is made:

```sh
kubectl -n starfleet get replicasets
```

```text
NAME                DESIRED   CURRENT   READY   AGE
bridge-585cb74967   0         0         0       47s
bridge-7c4d55dc6b   5         5         5       56s
bridge-7cb6bf8946   0         0         0       65s
```

![Diagram: rollout undo scales the broken ReplicaSet down and the previous ReplicaSet up again, under a new revision number](images/rollback.svg)

## Go back further

`--to-revision` picks any revision from the history. Go back to revision 1, the first nginx 1.30.8:

```sh
kubectl -n starfleet rollout undo deployment/bridge --to-revision=1
kubectl -n starfleet rollout status deployment/bridge
kubectl -n starfleet rollout history deployment/bridge
```

```text
deployment.apps/bridge rolled back
deployment "bridge" successfully rolled out
deployment.apps/bridge 
REVISION  CHANGE-CAUSE
3         nginx 1.31.99
4         nginx 1.31.10
5         <none>
```

The output is shortened: the warning and the waiting lines are left out. The revision number is also on the Deployment itself, in the annotation `deployment.kubernetes.io/revision`:

```sh
kubectl -n starfleet get deployment bridge -o jsonpath='{.metadata.annotations.deployment\.kubernetes\.io/revision} {.spec.template.spec.containers[0].image}{"\n"}'
```

```text
5 docker.io/library/nginx:1.30.8-alpine
```

A Deployment keeps ten old ReplicaSets by default. The field `spec.revisionHistoryLimit` changes that number.

Your file `bridge-deployment.yaml` still says nginx 1.31.10. After a rollback, put the working image into the file too, or the next `kubectl apply` ships the version you just left.

## Clean up

Delete the Deployment. Its ReplicaSets and Pods go with it:

```sh
kubectl delete -f bridge-deployment.yaml
```

```text
deployment.apps "bridge" deleted from starfleet namespace
```

## Common pitfalls

> [!WARNING]
> - `kubectl rollout undo` without `--to-revision` goes back one step. Run twice, it returns to the broken version.
> - A rollback does not change your manifest. Fix the file, or the next apply repeats the broken rollout.
> - `kubectl rollout status` waits forever without `--timeout` when a rollout is stuck. A script should set one.
