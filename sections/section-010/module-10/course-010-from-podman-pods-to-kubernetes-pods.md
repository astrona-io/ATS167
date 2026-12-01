# From Podman Pods To Kubernetes Pods

Kubernetes never runs a bare container. It always wraps one or more containers in a Pod, and it schedules, starts and removes the Pod as one unit. This part explains what a Pod is, how it relates to the Podman pods you may already know, and how you create one from a manifest.

## What a Pod is

A Pod is the smallest object Kubernetes can run. It holds one or more containers that always run together on the same node. The containers of a Pod share one network namespace, so they share one IP address and one set of ports, and they can reach each other on `localhost`. They can also share storage volumes.

Podman borrowed the idea and the name. A Podman pod also groups containers that share a network namespace, and `podman kube generate` can even write a Kubernetes manifest from it, as [Podman Fundamentals: Toward Kubernetes And Services](https://github.com/astrona-io/ATS147) shows. The difference is who runs the pod. Podman runs it on the one machine where you typed the command. In Kubernetes you send the Pod to the API server, the scheduler picks a node for it, and the kubelet on that node starts its containers through the container runtime.

![Diagram: a Podman pod runs on the machine where you type the command; a Kubernetes Pod is stored by the API server, placed on a node by the scheduler and started by the kubelet](images/podman-and-kubernetes-pods.svg)

The drawing compares the two paths. The containers inside the pod look the same; the work around them is different.

## Write a Pod manifest

Open `bridge-pod.yaml` in `nano` and add this:

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: bridge
  namespace: starfleet
  labels:
    app: bridge
spec:
  containers:
  - name: web
    image: docker.io/library/nginx:1.30.8-alpine
    ports:
    - containerPort: 80
```

A Pod is in the core API group, so its `apiVersion` is just `v1`. The `spec.containers` list has one entry per container. Each container needs a `name`, unique inside the Pod, and an `image`. The `containerPort` entry documents the port the container listens on.

Create the Pod:

```sh
kubectl apply -f bridge-pod.yaml
```

```text
pod/bridge created
```

## Find the Pod on a node

List the Pod with the `-o wide` option, which adds the Pod's IP address and its node:

```sh
kubectl -n starfleet get pod bridge -o wide
```

```text
NAME     READY   STATUS    RESTARTS   AGE   IP           NODE                                     NOMINATED NODE   READINESS GATES
bridge   1/1     Running   0          1s    10.244.1.2   astro-ats-167-playground-010-01-worker   <none>           <none>
```

The Pod got its own IP address from the cluster network, and the scheduler placed it on the worker node. Ages and IP addresses differ on your screen. `READY 1/1` means one of one containers is ready.

The events of the Pod show which component did each step:

```sh
kubectl -n starfleet describe pod bridge
```

```text
...
Events:
  Type    Reason     Age   From               Message
  ----    ------     ----  ----               -------
  Normal  Scheduled  1s    default-scheduler  Successfully assigned starfleet/bridge to astro-ats-167-playground-010-01-worker
  Normal  Pulled     0s    kubelet            spec.containers{web}: Container image "docker.io/library/nginx:1.30.8-alpine" already present on machine and can be accessed by the pod
  Normal  Created    0s    kubelet            spec.containers{web}: Container created
  Normal  Started    0s    kubelet            spec.containers{web}: Container started
```

The output is shortened to the events. The scheduler (`default-scheduler`) assigned the node. The kubelet on that node found the image, created the container and started it.

## A Pod cannot gain a container

Most fields of a running Pod cannot change. If you add a second container to the manifest and apply it again, the API server refuses:

```text
The Pod "bridge" is invalid: spec.containers: Forbidden: pod updates may not add or remove containers
```

To change the containers, delete the Pod and create it again. This is one reason you rarely create Pods by hand: a Deployment replaces its Pods for you when you change the template.

Clean up the Pod:

```sh
kubectl delete -f bridge-pod.yaml
```

```text
pod "bridge" deleted from starfleet namespace
```

You now know what a Pod is, how it compares to a Podman pod, and how the scheduler and the kubelet bring it to life. The next part follows a Pod through its phases.

## Common pitfalls

> [!WARNING]
> - A Pod runs on exactly one node. It never spreads its containers over several nodes.
> - A bare Pod has no controller. When you delete it, or its node fails, nothing creates it again.
> - You cannot add or remove containers in a running Pod. Delete it and create it again, or use a Deployment.
