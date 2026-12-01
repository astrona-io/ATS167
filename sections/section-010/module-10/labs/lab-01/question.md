# Run A Two-Container Pod

The namespace `starfleet-167-010-01-01` runs the Pod `shuttle` with one container, `web` (nginx on port 80). The manifest `~/resources/shuttle-pod.yaml` describes it.

1. Give the Pod `shuttle` a second container named `relay`, with the image `docker.io/curlimages/curl:8.22.0`, next to `web`.
2. Make `relay` request `http://localhost:80/` every 5 seconds, so that `web` logs the requests.

You are done when `astrona submit --watch` shows every check passing. Keep the Pod name `shuttle` and the `web` container unchanged.
