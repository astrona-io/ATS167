---
title: Why The Pods Crash And Stay Unready
order: 1
summary: How the two faults of the lab show up, and which output points at each one.
---

# Why The Pods Crash And Stay Unready

The lab has two faults that hide each other.

The first is the command. `nginx -g` takes extra configuration directives, and each directive must end with `;`. Without it, nginx stops at once with exit code 1. The kubelet restarts the container, waits longer each time, and the Pod shows `CrashLoopBackOff`. `kubectl describe pod` shows the exit code, and `kubectl logs` shows nginx's own message.

The second is the readiness probe. It asks port 8080, where nothing listens. While nginx crashes, the probe never gets a chance, so this fault only shows once the command works: the Pods then run with `READY 0/1`, and the events say `Readiness probe failed: ... connect: connection refused`. A readiness probe that fails does not restart the container, so `RESTARTS` stays at 0.

Both fixes go into the Pod template of the Deployment. Applying it starts a new ReplicaSet, and its Pods are created with the fixed template. The check looks at the Pods of that newest template, so the restarts of the old broken Pods do not count.
