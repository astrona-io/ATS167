# A First Look At StatefulSets

The Pods of a Deployment are interchangeable. They get random names, share one template and no storage of their own. A database cluster does not work that way: each member has a role, a name the others know, and its own data. A StatefulSet gives each Pod exactly that.

## What a StatefulSet adds

| | Deployment | StatefulSet |
|---|---|---|
| Pod names | random, such as `bridge-7cb6bf8946-hlpxp` | numbered: `vault-0`, `vault-1` |
| Start order | all at once | one after another, from 0 up |
| Storage | shared or none | one volume claim per Pod, kept when the Pod is replaced |
| Network name | through a Service only | each Pod has its own DNS name through a headless Service |

## Create a StatefulSet

Open `vault-statefulset.yaml` in `nano` and add this:

```yaml
apiVersion: v1
kind: Service
metadata:
  name: vault
  namespace: starfleet
spec:
  clusterIP: None
  selector:
    app: vault
---
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: vault
  namespace: starfleet
spec:
  serviceName: vault
  replicas: 2
  selector:
    matchLabels:
      app: vault
  template:
    metadata:
      labels:
        app: vault
    spec:
      containers:
      - name: store
        image: docker.io/library/busybox:1.37.0
        command: ["sh", "-c", "date >> /data/starts; cat /data/starts; sleep 3600"]
        volumeMounts:
        - name: data
          mountPath: /data
  volumeClaimTemplates:
  - metadata:
      name: data
    spec:
      accessModes: ["ReadWriteOnce"]
      resources:
        requests:
          storage: 100Mi
```

The new parts:

- The Service with `clusterIP: None` is a headless Service. It gives each Pod a DNS name such as `vault-0.vault`. Services get their own course later; here the Service is only needed because `serviceName` points to it.
- `volumeClaimTemplates` asks for a PersistentVolumeClaim, a request for storage, for each Pod. The playground's StorageClass `standard` creates the volume on the node.
- The container adds the current time to `/data/starts` and prints the file, so you can see whether the data survives.

```sh
kubectl apply -f vault-statefulset.yaml
kubectl -n starfleet rollout status statefulset/vault
kubectl -n starfleet get statefulset,pods,pvc
```

```text
service/vault created
statefulset.apps/vault created
Waiting for 2 pods to be ready...
Waiting for 1 pods to be ready...
partitioned roll out complete: 2 new pods have been updated...
NAME                     READY   AGE
statefulset.apps/vault   2/2     10s

NAME          READY   STATUS    RESTARTS   AGE
pod/vault-0   1/1     Running   0          10s
pod/vault-1   1/1     Running   0          5s

NAME                                 STATUS   VOLUME                                     CAPACITY   ACCESS MODES   STORAGECLASS   VOLUMEATTRIBUTESCLASS   AGE
persistentvolumeclaim/data-vault-0   Bound    pvc-472aaa71-23ed-40ac-9cfa-a68510ddfb48   100Mi      RWO            standard       <unset>                 10s
persistentvolumeclaim/data-vault-1   Bound    pvc-4d9fe0cf-82c7-4586-acc9-e550d059cfca   100Mi      RWO            standard       <unset>                 5s
```

The output is shortened: a repeated waiting line is left out. `vault-1` is five seconds younger: it started only when `vault-0` was ready. Each Pod has its own claim, named after the template and the Pod.

## Replace a Pod

Delete `vault-0` and look again:

```sh
kubectl -n starfleet delete pod vault-0
kubectl -n starfleet get pods
kubectl -n starfleet logs vault-0
```

```text
pod "vault-0" deleted from starfleet namespace
NAME      READY   STATUS    RESTARTS   AGE
vault-0   1/1     Running   0          1s
vault-1   1/1     Running   0          41s
Tue Dec  1 12:33:17 UTC 2026
Tue Dec  1 12:33:59 UTC 2026
```

The new Pod has the same name, `vault-0`, and the same claim `data-vault-0`. The file holds two start times: the data from the first Pod survived.

## Clean up

Deleting a StatefulSet keeps the claims, so no data is lost by accident. Delete them yourself:

```sh
kubectl delete -f vault-statefulset.yaml
kubectl -n starfleet delete pvc data-vault-0 data-vault-1
```

```text
service "vault" deleted from starfleet namespace
statefulset.apps "vault" deleted from starfleet namespace
persistentvolumeclaim "data-vault-0" deleted from starfleet namespace
persistentvolumeclaim "data-vault-1" deleted from starfleet namespace
```

StatefulSets have more to them: ordered updates, scaling down from the highest number, and storage in depth. A later course covers storage.

## Common pitfalls

> [!WARNING]
> - A StatefulSet does not make an application replicate its data. The application must know how to work as a cluster; the StatefulSet only gives it stable names and storage.
> - Deleting the StatefulSet leaves the PersistentVolumeClaims. Delete them when you no longer need the data.
> - `serviceName` must name a headless Service, with `clusterIP: None`.
