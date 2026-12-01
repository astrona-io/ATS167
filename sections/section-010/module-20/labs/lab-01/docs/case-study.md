# Starting Environment

The namespace `starfleet-167-010-02-01` runs the Deployment `bridge`: 3 replicas of the container `web` with `docker.io/library/nginx:1.30.8-alpine`.

The lab terminal has the manifest `~/resources/bridge-deployment.yaml`, which describes the same Deployment. Both nginx images are already loaded on the nodes.
