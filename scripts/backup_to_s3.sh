#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 2 ]]; then
  echo "Usage: $0 <local_dir> <s3_bucket_uri>"
  echo "Example: $0 reports s3://devsecops-dev-artifacts-1234/backups/"
  exit 1
fi

LOCAL_DIR="$1"
S3_URI="$2"

if [[ ! -d "${LOCAL_DIR}" ]]; then
  echo "Directory not found: ${LOCAL_DIR}"
  exit 1
fi

aws s3 sync "${LOCAL_DIR}" "${S3_URI}" --delete
echo "Backup complete: ${LOCAL_DIR} -> ${S3_URI}"
