# Starting Environment

The namespace `starfleet-167-010-04-01` has the Deployment `probe` with two replicas of the container `web` (docker.io/library/nginx:1.30.8-alpine). Its Pods do not become ready: they restart again and again and show `CrashLoopBackOff`.

The lab terminal has the manifest `~/resources/probe-deployment.yaml`, which describes the same Deployment.
