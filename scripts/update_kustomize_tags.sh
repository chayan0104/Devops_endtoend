#!/usr/bin/env bash
set -euo pipefail

OVERLAY="${1:-dev}"
BACKEND_TAG="${2:?backend tag required}"
FRONTEND_TAG="${3:?frontend tag required}"
FILE="k8s/overlays/${OVERLAY}/kustomization.yaml"

if [[ ! -f "${FILE}" ]]; then
  echo "Kustomization file not found: ${FILE}"
  exit 1
fi

sed -i "/name: devsecops\\/backend/{n;s/newTag: .*/newTag: ${BACKEND_TAG}/;}" "${FILE}"
sed -i "/name: devsecops\\/frontend/{n;s/newTag: .*/newTag: ${FRONTEND_TAG}/;}" "${FILE}"

echo "Updated ${FILE} with backend=${BACKEND_TAG}, frontend=${FRONTEND_TAG}"
