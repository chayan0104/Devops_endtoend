#!/usr/bin/env bash
set -euo pipefail

docker run --rm -v "$PWD:/repo" zricethezav/gitleaks:8.21.2 \
  detect \
  --source /repo \
  --no-git \
  --redact \
  --exit-code 1
