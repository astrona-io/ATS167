# Summary

A Pod is the smallest object Kubernetes runs. It holds one or more containers that run together on one node and share one network namespace, so they share one IP address and reach each other on `localhost`. A Podman pod groups containers the same way on one machine. In Kubernetes, the API server stores the Pod, the scheduler picks a node, and the kubelet starts the containers through the container runtime. Most fields of a running Pod cannot change; to add a container, you create the Pod again.

A Pod moves through phases. It is `Pending` while it waits for a node or for its images, `Running` once its containers run, and `Succeeded` or `Failed` when all containers have ended. The `restartPolicy` decides whether ended containers start again: with the default `Always`, a Pod never finishes. Each container also has its own state, and `kubectl describe` shows the events that explain a waiting Pod.

A second container in a Pod, a sidecar, fits a helper that must sit next to the main container. `kubectl logs -c` and `kubectl exec -c` pick the container. Init containers run to completion before the main containers start.

Key facts to remember:

- A Pod runs on one node; its containers share an IP address and `localhost`.
- Phases: `Pending`, `Running`, `Succeeded`, `Failed`, `Unknown`.
- `restartPolicy`: `Always` (default), `OnFailure`, `Never`.
- Use `-c <container>` with `kubectl logs` and `kubectl exec` in a multi-container Pod.

<!-- astrona:playground:destroy -->
