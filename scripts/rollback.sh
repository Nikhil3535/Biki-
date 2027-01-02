#!/usr/bin/env bash

set -Eeuo pipefail

echo "Starting rollback..."

URL=$(cat previous-url.txt)
EXPECTED_RELEASE="$1"

echo "Verifying previous application..."

bash scripts/verify-candidate.sh "$URL" "$EXPECTED_RELEASE"

echo "Restoring previous application..."

echo "$URL" > active-url.txt

echo "ROLLBACK SUCCESSFUL"
echo "Active URL: $URL"
