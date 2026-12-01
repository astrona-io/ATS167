# Roll Out A New Version And Roll Back

The namespace `starfleet-167-010-02-01` runs the Deployment `bridge`, with 3 replicas of nginx 1.30.8. The manifest `~/resources/bridge-deployment.yaml` describes it.

1. Scale `bridge` to 4 replicas.
2. Roll `bridge` out to the image `docker.io/library/nginx:1.31.10-alpine`, and wait until the rollout has finished.
3. Roll `bridge` back to the previous version, `docker.io/library/nginx:1.30.8-alpine`, with the rollout history.

You are done when `astrona submit --watch` shows every check passing. Keep the Deployment name `bridge` and the container name `web`.
