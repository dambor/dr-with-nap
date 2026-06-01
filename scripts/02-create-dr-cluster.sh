#!/usr/bin/env bash
# Create the DR regional cluster in us-central1 at a reduced baseline.
# It runs a skeleton crew at idle and scales to match primary on failover.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/00-env.sh"

gcloud container clusters create "${DR_CLUSTER}" \
  --project "${PROJECT_ID}" \
  --region "${DR_REGION}" \
  --release-channel "${RELEASE_CHANNEL}" \
  --machine-type "${BASE_MACHINE_TYPE}" \
  --enable-autoscaling \
  --num-nodes "${DR_MIN_NODES}" \
  --min-nodes "${DR_MIN_NODES}" \
  --max-nodes "${DR_MAX_NODES}" \
  --enable-autorepair \
  --enable-autoupgrade

gcloud container clusters get-credentials "${DR_CLUSTER}" \
  --region "${DR_REGION}" --project "${PROJECT_ID}"

echo "DR cluster '${DR_CLUSTER}' ready in ${DR_REGION} (baseline ${DR_MIN_NODES} node/zone)."
