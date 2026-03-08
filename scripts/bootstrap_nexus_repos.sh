#!/usr/bin/env bash
set -euo pipefail

NEXUS_URL="${1:-http://localhost:8082}"
NEXUS_USER="${2:-admin}"
NEXUS_PASS="${3:-}"

if [[ -z "${NEXUS_PASS}" ]]; then
  echo "Usage: $0 <nexus_url> <nexus_user> <nexus_password>"
  echo "Example: $0 http://localhost:8082 admin '<password>'"
  exit 1
fi

create_repo() {
  local name="$1"
  local version_policy="$2"

  curl -sS -u "${NEXUS_USER}:${NEXUS_PASS}" \
    -H "Content-Type: application/json" \
    -X POST "${NEXUS_URL}/service/rest/v1/repositories/maven/hosted" \
    -d "{
      \"name\": \"${name}\",
      \"online\": true,
      \"storage\": {
        \"blobStoreName\": \"default\",
        \"strictContentTypeValidation\": true,
        \"writePolicy\": \"ALLOW\"
      },
      \"maven\": {
        \"versionPolicy\": \"${version_policy}\",
        \"layoutPolicy\": \"STRICT\",
        \"contentDisposition\": \"ATTACHMENT\"
      }
    }" || true
}

create_repo "maven-releases" "RELEASE"
create_repo "maven-snapshots" "SNAPSHOT"

echo "Requested Nexus repositories: maven-releases, maven-snapshots"
