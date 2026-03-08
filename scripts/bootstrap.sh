#!/usr/bin/env bash
set -euo pipefail

required_tools=(git docker kubectl terraform ansible-playbook trivy mvn npm python3 helm)
missing=()

for tool in "${required_tools[@]}"; do
  if ! command -v "${tool}" >/dev/null 2>&1; then
    missing+=("${tool}")
  fi
done

if [[ ${#missing[@]} -gt 0 ]]; then
  echo "Missing required tools: ${missing[*]}"
  exit 1
fi

echo "All required tools are installed."
echo "Starting local CI/CD tools stack..."
docker compose -f docker/docker-compose.tools.yml up -d
echo "Bootstrap complete."
