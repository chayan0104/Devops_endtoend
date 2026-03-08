#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="${1:-falco}"
VALUES_FILE="${2:-k8s/addons/falco/falco-values.yaml}"

helm repo add falcosecurity https://falcosecurity.github.io/charts
helm repo update

helm upgrade --install falco falcosecurity/falco \
  --namespace "${NAMESPACE}" \
  --create-namespace \
  -f "${VALUES_FILE}"

echo "Falco installed in namespace ${NAMESPACE}."
echo "Validate with: kubectl get pods -n ${NAMESPACE}"
