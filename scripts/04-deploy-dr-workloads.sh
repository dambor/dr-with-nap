#!/usr/bin/env bash
# Deploy the warm DR footprint: ComputeClass, prewarm buffer, and the
# reduced-replica application. Run against the DR cluster context.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/00-env.sh"
MANIFESTS="${SCRIPT_DIR}/../manifests"

gcloud container clusters get-credentials "${DR_CLUSTER}" \
  --region "${DR_REGION}" --project "${PROJECT_ID}"

kubectl create namespace "${APP_NAMESPACE}" \
  --context "${DR_CONTEXT}" --dry-run=client -o yaml | \
  kubectl apply --context "${DR_CONTEXT}" -f -

# Order matters: ComputeClass and buffer template before the buffer that uses them.
kubectl apply --context "${DR_CONTEXT}" -f "${MANIFESTS}/computeclass-hpc.yaml"
kubectl apply --context "${DR_CONTEXT}" -f "${MANIFESTS}/buffer-pod-template.yaml"
kubectl apply --context "${DR_CONTEXT}" -f "${MANIFESTS}/app-deployment.yaml"

# Percentage-based buffer is the DR default; swap for the fixed one if preferred.
kubectl apply --context "${DR_CONTEXT}" -f "${MANIFESTS}/capacitybuffer-percentage.yaml"

# Start the DR app at its reduced warm baseline.
kubectl scale deployment "${APP_DEPLOYMENT}" \
  --replicas "${APP_DR_REPLICAS}" \
  --namespace "${APP_NAMESPACE}" \
  --context "${DR_CONTEXT}"

echo "DR warm footprint deployed: ${APP_DR_REPLICAS} replicas + prewarm buffer."
