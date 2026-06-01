#!/usr/bin/env bash
# Create the PRIMARY regional cluster in us-east1.
# Regional => control plane and nodes are HA across zones within the region.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/00-env.sh"

gcloud container clusters create "${PRIMARY_CLUSTER}" \
  --project "${PROJECT_ID}" \
  --region "${PRIMARY_REGION}" \
  --release-channel "${RELEASE_CHANNEL}" \
  --machine-type "${BASE_MACHINE_TYPE}" \
  --enable-autoscaling \
  --num-nodes "${PRIMARY_MIN_NODES}" \
  --min-nodes "${PRIMARY_MIN_NODES}" \
  --max-nodes "${PRIMARY_MAX_NODES}" \
  --enable-autorepair \
  --enable-autoupgrade

gcloud container clusters get-credentials "${PRIMARY_CLUSTER}" \
  --region "${PRIMARY_REGION}" --project "${PROJECT_ID}"

echo "Primary cluster '${PRIMARY_CLUSTER}' ready in ${PRIMARY_REGION}."
