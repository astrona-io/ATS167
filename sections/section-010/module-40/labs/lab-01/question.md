# Fix A Pod Stuck In CrashLoopBackOff

The Pods of the Deployment `probe` in the namespace `starfleet-167-010-04-01` restart again and again and never become ready. The manifest `~/resources/probe-deployment.yaml` describes the Deployment.

1. Find out why the container `web` stops, and fix it.
2. Make the readiness probe of `web` check the port nginx listens on.
3. Roll out the fix so that both replicas are ready.

You are done when `astrona submit --watch` shows every check passing. Keep the Deployment name `probe`, the container name `web` and the image `docker.io/library/nginx:1.30.8-alpine`.
