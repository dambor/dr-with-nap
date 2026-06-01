#!/usr/bin/env bash
# FAILOVER: scale the DR workload to full primary-equivalent capacity.
# Warm buffer nodes absorb pods immediately; NAP provisions the remaining surge.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/00-env.sh"

echo ">>> FAILOVER to ${DR_REGION}: scaling ${APP_DEPLOYMENT} to ${APP_FULL_REPLICAS} replicas"

# Raise NAP ceilings first so the autoscaler can provision surge capacity.
gcloud container clusters update "${DR_CLUSTER}" \
  --project "${PROJECT_ID}" \
  --region "${DR_REGION}" \
  --max-cpu "${NAP_SURGE_MAX_CPU}" \
  --max-memory "${NAP_SURGE_MAX_MEM}"

kubectl scale deployment "${APP_DEPLOYMENT}" \
  --replicas "${APP_FULL_REPLICAS}" \
  --namespace "${APP_NAMESPACE}" \
  --context "${DR_CONTEXT}"

echo ">>> Failover scale issued. Watch rollout:"
echo "    kubectl rollout status deployment/${APP_DEPLOYMENT} -n ${APP_NAMESPACE} --context ${DR_CONTEXT}"
