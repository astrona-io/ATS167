# Scaling And ReplicaSets

A Deployment describes a Pod template and a number of copies. This part creates one, looks at the ReplicaSet behind it, and changes the number of copies.

## Write the Deployment

Open `bridge-deployment.yaml` in `nano` and add this:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: bridge
  namespace: starfleet
spec:
  replicas: 3
  selector:
    matchLabels:
      app: bridge
  template:
    metadata:
      labels:
        app: bridge
    spec:
      containers:
      - name: web
        image: docker.io/library/nginx:1.30.8-alpine
        ports:
        - containerPort: 80
```

The fields that make it a Deployment:

- `replicas` is the number of Pods you want.
- `template` is a Pod manifest without a name. Every Pod of the Deployment is made from it.
- `selector` tells the Deployment which Pods belong to it. It must match the labels in the template, here `app: bridge`.

Apply it and wait for the Pods:

```sh
kubectl apply -f bridge-deployment.yaml
kubectl -n starfleet rollout status deployment/bridge
```

```text
deployment.apps/bridge created
Waiting for deployment "bridge" rollout to finish: 0 of 3 updated replicas are available...
Waiting for deployment "bridge" rollout to finish: 1 of 3 updated replicas are available...
Waiting for deployment "bridge" rollout to finish: 2 of 3 updated replicas are available...
deployment "bridge" successfully rolled out
```

`kubectl rollout status` waits until every Pod of the Deployment is up, and then returns. That makes it handy in scripts too: it exits with an error when the rollout does not finish.

## The ReplicaSet behind the Deployment

List the ReplicaSets and Pods with the label `app=bridge`:

```sh
kubectl -n starfleet get replicasets,pods -l app=bridge
```

```text
NAME                                DESIRED   CURRENT   READY   AGE
replicaset.apps/bridge-7cb6bf8946   3         3         3       1s

NAME                          READY   STATUS    RESTARTS   AGE
pod/bridge-7cb6bf8946-hlpxp   1/1     Running   0          1s
pod/bridge-7cb6bf8946-jnfwn   1/1     Running   0          1s
pod/bridge-7cb6bf8946-jvtrv   1/1     Running   0          1s
```

The Deployment created one ReplicaSet, and the ReplicaSet created three Pods. The part `7cb6bf8946` is a hash of the Pod template. Each version of the template gets its own ReplicaSet, and that is what makes rolling updates and rollbacks possible, as the next parts show.

## Scale with a command

`kubectl scale` changes the number of replicas right away:

```sh
kubectl -n starfleet scale deployment bridge --replicas=5
kubectl -n starfleet rollout status deployment/bridge
kubectl -n starfleet get deployment bridge
```

```text
deployment.apps/bridge scaled
Waiting for deployment "bridge" rollout to finish: 3 of 5 updated replicas are available...
Waiting for deployment "bridge" rollout to finish: 4 of 5 updated replicas are available...
deployment "bridge" successfully rolled out
NAME     READY   UP-TO-DATE   AVAILABLE   AGE
bridge   5/5     5            5           2s
```

The columns of a Deployment:

- `READY`: ready Pods out of wanted Pods.
- `UP-TO-DATE`: Pods made from the newest template.
- `AVAILABLE`: Pods that are ready and serve.

Scaling does not change the template, so it creates no new ReplicaSet. The same ReplicaSet now wants five Pods:

```sh
kubectl -n starfleet get replicasets
```

```text
NAME                DESIRED   CURRENT   READY   AGE
bridge-7cb6bf8946   5         5         5       2s
```

## Keep the file in step

The cluster now runs five Pods, but `bridge-deployment.yaml` still says `replicas: 3`. The next `kubectl apply` of that file sets the count back to three. Open `bridge-deployment.yaml` in `nano` and change the line:

```yaml
  replicas: 5
```

Use `kubectl scale` for a quick change, such as more Pods during a busy hour, and write the count into the manifest when it should last.

## Common pitfalls

> [!WARNING]
> - The `selector` must match the labels of the template. If they differ, the API server rejects the Deployment.
> - `kubectl scale` changes only the cluster. The next `kubectl apply` of an old file sets the old count again.
> - Scaling to `0` stops all Pods but keeps the Deployment. `kubectl delete` removes it.
