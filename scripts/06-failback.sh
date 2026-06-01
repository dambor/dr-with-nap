#!/usr/bin/env bash
# FAILBACK: return DR to its warm baseline after primary has recovered and
# traffic has been shifted back to us-east1.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/00-env.sh"

echo ">>> FAILBACK: returning ${APP_DEPLOYMENT} to warm baseline (${APP_DR_REPLICAS} replicas)"

kubectl scale deployment "${APP_DEPLOYMENT}" \
  --replicas "${APP_DR_REPLICAS}" \
  --namespace "${APP_NAMESPACE}" \
  --context "${DR_CONTEXT}"

# Restore the steady-state NAP ceilings.
gcloud container clusters update "${DR_CLUSTER}" \
  --project "${PROJECT_ID}" \
  --region "${DR_REGION}" \
  --max-cpu "${NAP_MAX_CPU}" \
  --max-memory "${NAP_MAX_MEM}"

echo ">>> DR returned to warm baseline. optimize-utilization will reclaim surge nodes."
