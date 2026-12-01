---
title: Common Mistakes
order: 2
summary: The mistakes that keep the two checks from passing.
---

# Common Mistakes

## The relay container restarts again and again

Without a loop in `command`, curl makes one request and exits. With the default `restartPolicy: Always`, the kubelet restarts it, and after a few restarts the Pod shows `CrashLoopBackOff`. Use the `while true` loop.

## The request goes to the Pod name or the wrong port

`relay` must use `http://localhost:80/`. nginx listens on port 80 inside the Pod; there is no Service in this lab, so a name such as `shuttle` does not resolve.

## The Pod was renamed

The checks read the Pod `shuttle`. A Pod with another name, even with the right containers, does not count.
