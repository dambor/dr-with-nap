#!/usr/bin/env bash
# Enable Node Auto-Provisioning (NAP) on the DR cluster and bias it toward
# tight utilization so idle nodes don't linger.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/00-env.sh"

gcloud container clusters update "${DR_CLUSTER}" \
  --project "${PROJECT_ID}" \
  --region "${DR_REGION}" \
  --enable-autoprovisioning \
  --min-cpu "${NAP_MIN_CPU}" --max-cpu "${NAP_MAX_CPU}" \
  --min-memory "${NAP_MIN_MEM}" --max-memory "${NAP_MAX_MEM}" \
  --autoprovisioning-scopes "https://www.googleapis.com/auth/cloud-platform" \
  --autoprovisioning-locations "${DR_ZONES}" \
  --enable-autoprovisioning-autorepair \
  --enable-autoprovisioning-autoupgrade

# Pack pods tightly so warm/idle nodes are reclaimed quickly on the DR side.
gcloud container clusters update "${DR_CLUSTER}" \
  --project "${PROJECT_ID}" \
  --region "${DR_REGION}" \
  --autoscaling-profile optimize-utilization

echo "NAP enabled on '${DR_CLUSTER}' (cpu ${NAP_MIN_CPU}-${NAP_MAX_CPU}, mem ${NAP_MIN_MEM}-${NAP_MAX_MEM})."
