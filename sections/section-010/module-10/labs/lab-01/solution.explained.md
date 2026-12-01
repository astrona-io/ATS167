---
title: Why The Pod Must Be Created Again
order: 1
summary: Why a running Pod cannot gain a container, and why the two containers reach each other on localhost.
---

# Why The Pod Must Be Created Again

The API server allows only a few changes to a running Pod, such as a new container image. Adding or removing a container changes the Pod's structure, so the API server rejects it with `pod updates may not add or remove containers`. You delete the Pod and create it again from the changed manifest.

All containers of a Pod share one network namespace. The kubelet sets it up once for the Pod, and the container runtime joins every container to it. That is why `relay` reaches nginx on `localhost:80`, and why nginx logs the client address `::1` or `127.0.0.1`.

A Deployment would do the delete-and-create for you: when you change its Pod template, it replaces the old Pods with new ones.
