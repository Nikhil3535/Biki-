
#!/usr/bin/env bash

set -Eeuo pipefail
apt-get update -qq
apt-get install -y -qq jq curl

IMAGE="${REGION}-docker.pkg.dev/${PROJECT_ID}/${REPOSITORY}/${IMAGE_NAME}:${COMMIT_SHA}"
TAG="candidate-${COMMIT_SHA:0:8}"

echo "Deploying candidate revision..."

gcloud run deploy "${SERVICE}" \
  --image "${IMAGE}" \
  --region "${REGION}" \
  --no-traffic \
  --tag "${TAG}" \
  --set-env-vars "RELEASE=${COMMIT_SHA}" \
  --allow-unauthenticated \
  --quiet

echo "Getting candidate URL..."

URL="$(
  gcloud run services describe "${SERVICE}" \
    --region "${REGION}" \
    --format=json |
  jq -r --arg tag "${TAG}" \
    '.status.traffic[] | select(.tag == $tag) | .url'
)"

if [[ -z "${URL}" ]]; then
  echo "ERROR: Candidate URL not found"
  exit 1
fi

echo "Candidate URL: ${URL}"

echo "Finding candidate revision..."

REVISION="$(
  gcloud run services describe "${SERVICE}" \
    --region "${REGION}" \
    --format=json |
  jq -r --arg tag "${TAG}" \
    '.status.traffic[] | select(.tag == $tag) | .revisionName'
)"

if [[ -z "${REVISION}" ]]; then
  echo "ERROR: Candidate revision not found"
  exit 1
fi

echo "Candidate revision: ${REVISION}"

echo "Checking Cloud Run revision readiness..."

READY_STATUS="$(
  gcloud run revisions describe "${REVISION}" \
    --region "${REGION}" \
    --format=json |
  jq -r '
    [.status.conditions[]? | select(.type == "Ready") | .status][0] // "False"
  '
)"

if [[ "${READY_STATUS}" != "True" ]]; then
  echo "ERROR: Cloud Run revision is not ready"
  exit 1
fi

echo "Cloud Run revision is ready."

echo "Checking application health..."

HEALTH="$(
  curl --fail --silent --show-error \
    --connect-timeout 5 \
    --max-time 15 \
    "${URL}/health"
)"

echo "${HEALTH}"

RELEASE="$(
  echo "${HEALTH}" |
  sed -n 's/.*"release":"\([^"]*\)".*/\1/p'
)"

if [[ "${RELEASE}" != "${COMMIT_SHA}" ]]; then
  echo "ERROR: Release ID mismatch"
  exit 1
fi

echo "Release ID verified."

echo "Checking application readiness..."

READY="$(
  curl --fail --silent --show-error \
    --connect-timeout 5 \
    --max-time 15 \
    "${URL}/ready"
)"

echo "${READY}"

if ! echo "${READY}" | grep -q '"ready":true'; then
  echo "ERROR: Application is not ready"
  exit 1
fi

echo "All candidate checks passed."

echo "Promoting candidate to normal traffic..."

gcloud run services update-traffic "${SERVICE}" \
  --region "${REGION}" \
  --to-tags "${TAG}=100" \
  --quiet

echo "Deployment and promotion successful."
echo "Release: ${COMMIT_SHA}"
echo "URL: ${URL}"
