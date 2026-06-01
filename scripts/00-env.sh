#!/usr/bin/env bash
# Shared configuration sourced by every other script.
# Edit these values for your environment, then run the numbered scripts in order.

set -euo pipefail

# --- Project ---------------------------------------------------------------
export PROJECT_ID="${PROJECT_ID:-$(gcloud config get-value project 2>/dev/null)}"

# --- Regions ---------------------------------------------------------------
export PRIMARY_REGION="us-east1"
export DR_REGION="us-central1"
export DR_ZONES="us-central1-a,us-central1-b,us-central1-c"

# --- Cluster names ---------------------------------------------------------
export PRIMARY_CLUSTER="primary-cluster"
export DR_CLUSTER="dr-cluster"

# --- Release channel / version --------------------------------------------
# CapacityBuffer (Active Buffer) requires 1.35.2-gke.1842000 or later.
export RELEASE_CHANNEL="rapid"

# --- Baseline node pool sizing --------------------------------------------
export PRIMARY_MIN_NODES=3
export PRIMARY_MAX_NODES=30
export DR_MIN_NODES=1      # per zone -> 3 nodes total at idle
export DR_MAX_NODES=30
export BASE_MACHINE_TYPE="e2-standard-4"

# --- NAP resource ceilings on DR ------------------------------------------
export NAP_MIN_CPU=1
export NAP_MAX_CPU=500
export NAP_MIN_MEM=1
export NAP_MAX_MEM=2000
# Surge ceilings applied during failover (05-failover.sh).
export NAP_SURGE_MAX_CPU=1000
export NAP_SURGE_MAX_MEM=4000

# --- Application -----------------------------------------------------------
export APP_NAMESPACE="my-app"
export APP_DEPLOYMENT="my-app-deployment"
export APP_DR_REPLICAS=10    # reduced baseline on the warm DR cluster
export APP_FULL_REPLICAS=100 # full primary-equivalent count on failover

# --- Derived kube contexts (set after `gcloud container clusters get-credentials`) ---
export PRIMARY_CONTEXT="gke_${PROJECT_ID}_${PRIMARY_REGION}_${PRIMARY_CLUSTER}"
export DR_CONTEXT="gke_${PROJECT_ID}_${DR_REGION}_${DR_CLUSTER}"

echo "Loaded DR config for project '${PROJECT_ID}': primary=${PRIMARY_REGION}, dr=${DR_REGION}"
