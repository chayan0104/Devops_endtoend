#!/usr/bin/env bash
set -euo pipefail

ENVIRONMENT="${1:-dev}"

if [[ "${ENVIRONMENT}" != "dev" && "${ENVIRONMENT}" != "prod" ]]; then
  echo "Environment must be 'dev' or 'prod'"
  exit 1
fi

kubectl apply -k "k8s/overlays/${ENVIRONMENT}"

NAMESPACE="${ENVIRONMENT}"
kubectl rollout status deployment/devsecops-backend -n "${NAMESPACE}" --timeout=180s
kubectl rollout status deployment/devsecops-frontend -n "${NAMESPACE}" --timeout=180s

echo "Deployment completed for ${ENVIRONMENT}."
