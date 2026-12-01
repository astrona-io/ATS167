# Summary

Probes let the kubelet ask a container about its health. A readiness probe decides whether the Pod gets traffic: while it fails, the Pod shows `READY 0/1` and is not restarted. A liveness probe decides whether the container still works: after `failureThreshold` failures in a row, the kubelet kills and restarts it. Probes use `httpGet`, `tcpSocket` or `exec`, and a startup probe protects slow starters.

Requests tell the scheduler what a container needs; a Pod whose requests fit on no node stays `Pending` with `Insufficient cpu` or `Insufficient memory`. Limits cap what it may use: over the CPU limit it is throttled, over the memory limit it is killed as `OOMKilled` with exit code 137. Requests and limits together set the QoS class: `Guaranteed`, `Burstable` or `BestEffort`.

`CrashLoopBackOff` means a container keeps stopping and the kubelet waits longer before each restart. `kubectl describe pod` shows the last state, reason and exit code, and `kubectl logs` shows what the program said. Fix the cause in the Deployment's template, not in the Pod.

A StatefulSet gives each Pod a stable numbered name, an ordered start and its own PersistentVolumeClaim, which stays when the Pod is replaced and when the StatefulSet is deleted.

Key facts to remember:

- Readiness failing: no traffic, no restart. Liveness failing: restart.
- Requests: scheduling. Limits: enforcement. CPU throttles, memory kills.
- `CrashLoopBackOff`: read `describe` (reason, exit code) and `logs`, then fix the template.
- StatefulSet: `name-0`, `name-1`, one claim per Pod, a headless Service.

<!-- astrona:playground:destroy -->
