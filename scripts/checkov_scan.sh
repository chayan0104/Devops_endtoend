#!/usr/bin/env bash
set -euo pipefail

MODE="${1:-soft}"
SOFT_FAIL="--soft-fail"

if [[ "${MODE}" == "strict" ]]; then
  SOFT_FAIL=""
fi

docker run --rm -v "$PWD:/repo" bridgecrew/checkov:3.2.286 \
  --directory /repo/infra/terraform \
  --framework terraform \
  --quiet \
  ${SOFT_FAIL}
