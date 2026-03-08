#!/usr/bin/env bash
set -euo pipefail

docker run --rm -i hadolint/hadolint < docker/backend.Dockerfile
docker run --rm -i hadolint/hadolint < docker/frontend.Dockerfile
