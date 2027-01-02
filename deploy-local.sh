#!/usr/bin/env bash

set -Eeuo pipefail

URL="$1"
RELEASE="$2"

echo "Checking current active application..."

CURRENT_URL=$(cat active-url.txt)

echo "Currently active: $CURRENT_URL"

echo "Running candidate verification gate..."

if bash scripts/verify-candidate.sh "$URL" "$RELEASE"; then

    echo "Saving previous application..."
    echo "$CURRENT_URL" > previous-url.txt

    echo "Promoting candidate..."
    echo "$URL" > active-url.txt

    echo "PROMOTION SUCCESSFUL"

else

    echo "PROMOTION FAILED"
    echo "Previous application remains active."

    exit 1
fi
