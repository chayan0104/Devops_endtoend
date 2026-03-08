#!/usr/bin/env bash
set -euo pipefail

BACKEND_IMAGE="${1:-devsecops/backend:latest}"
FRONTEND_IMAGE="${2:-devsecops/frontend:latest}"

echo "Running Trivy filesystem scan..."
trivy fs --severity HIGH,CRITICAL --exit-code 1 .

echo "Running Trivy configuration scan..."
trivy config --severity HIGH,CRITICAL --exit-code 1 .

echo "Running Trivy image scan for ${BACKEND_IMAGE}..."
trivy image --severity HIGH,CRITICAL --exit-code 1 "${BACKEND_IMAGE}"

echo "Running Trivy image scan for ${FRONTEND_IMAGE}..."
trivy image --severity HIGH,CRITICAL --exit-code 1 "${FRONTEND_IMAGE}"

echo "Trivy scan completed successfully."
