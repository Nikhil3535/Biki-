#!/usr/bin/env bash

set -Eeuo pipefail

URL="$1"
EXPECTED_RELEASE="$2"

echo "Checking application health..."

HEALTH=$(curl -fsS --max-time 10 "$URL/health")

echo "$HEALTH"

echo "Checking release ID..."

RELEASE=$(echo "$HEALTH" | jq -r '.release')

if [[ "$RELEASE" != "$EXPECTED_RELEASE" ]]; then
    echo "ERROR: Release ID mismatch"
    exit 1
fi

echo "Release ID verified."

echo "Checking application readiness..."

READY=$(curl -fsS --max-time 10 "$URL/ready")

echo "$READY"

if ! echo "$READY" | jq -e '.ready == true' > /dev/null; then
    echo "ERROR: Application is not ready"
    exit 1
fi

echo "All candidate checks passed."
