# GKE Cross-Region DR with NAP + Prewarming

Disaster-recovery topology for GKE: an active **primary** cluster in `us-east1`
and a warm **DR** cluster in `us-central1`. The DR cluster stays cheap on idle
days but absorbs failover traffic in seconds using **Node Auto-Provisioning
(NAP)** plus a prewarmed **CapacityBuffer** (GKE Active Buffer).

The goal: fast failover without paying for full duplicate capacity 24/7.

```
us-east1 (PRIMARY)                    us-central1 (DR)
Regional cluster                       Regional cluster
3 zones, full replica count            3 zones, skeleton crew + buffer
  |                                      |
  | -- replication (app data) ------->   |
  |                                      |
  |                               NAP enabled
  |                               CapacityBuffer: 20% warm buffer (Spot)
  |                               ComputeClass: correct machine family
  |                                      |
  FAILOVER TRIGGER  ------------------> kubectl scale --replicas=full
                                    Warm nodes absorb instantly
                                    NAP expands for remaining surge
```

## Repository layout

| Path | Purpose |
|------|---------|
| `scripts/00-env.sh`                | Shared variables sourced by every script |
| `scripts/01-create-primary-cluster.sh` | Create the `us-east1` primary regional cluster |
| `scripts/02-create-dr-cluster.sh`  | Create the `us-central1` DR regional cluster (reduced baseline) |
| `scripts/03-enable-nap-dr.sh`      | Enable Node Auto-Provisioning on the DR cluster |
| `scripts/04-deploy-dr-workloads.sh`| Apply ComputeClass, buffer, and the reduced-replica app to DR |
| `scripts/05-failover.sh`           | Scale DR to full capacity and lift NAP ceilings |
| `scripts/06-failback.sh`           | Return DR to its warm baseline after recovery |
| `manifests/computeclass-hpc.yaml`  | ComputeClass pinning warm nodes to the right machine family |
| `manifests/capacitybuffer-percentage.yaml` | Buffer tracking 20% of the app's replica count |
| `manifests/capacitybuffer-fixed.yaml` | Buffer holding a fixed warm floor |
| `manifests/buffer-pod-template.yaml`| PodTemplate the fixed buffer reserves capacity for |
| `manifests/app-deployment.yaml`    | Example workload (runs reduced on DR, full on failover) |

## Prerequisites

- `gcloud` and `kubectl` installed and authenticated.
- A project with the Kubernetes Engine API enabled.
- **GKE `1.35.2-gke.1842000` or later** — required for the Active Buffer
  (CapacityBuffer) API.
- **Standard mode** clusters with node-based billing. Active Buffer is not
  supported on Autopilot's pay-per-pod billing.
- Subnet IPv4 ranges sized for the DR cluster's *maximum* node count, not its
  baseline — NAP will provision well beyond the idle footprint on failover.

> **Preview notice:** As of April 2026 the CapacityBuffer API is in **Preview**
> (Pre-GA terms). Validate in non-prod first, and keep a balloon-pod /
> PriorityClass fallback ready until it reaches GA before relying on it for
> production failover.

## Quick start

```bash
# 1. Edit shared config (project, machine types, replica counts)
$EDITOR scripts/00-env.sh

# 2. Stand up both clusters
./scripts/01-create-primary-cluster.sh
./scripts/02-create-dr-cluster.sh

# 3. Turn on NAP and deploy the warm DR footprint
./scripts/03-enable-nap-dr.sh
./scripts/04-deploy-dr-workloads.sh

# 4. When disaster strikes
./scripts/05-failover.sh

# 5. Once primary is healthy again
./scripts/06-failback.sh
```

## How prewarming works

The CapacityBuffer reserves capacity using *virtual* (non-existent) pods that
the Cluster Autoscaler treats as pending demand, so warm nodes exist before the
real workload needs them. On failover, scaling the deployment schedules pods
onto that warm capacity with no node-provisioning delay; the buffer then returns
to pending and the autoscaler quietly provisions a replacement buffer in the
background. NAP handles any surge beyond the buffer by creating new node pools.

Three buffer strategies ship with this repo:

- **Percentage** (`capacitybuffer-percentage.yaml`) — buffer = 20% of the app's
  replica count; grows automatically with the workload. Default for DR.
- **Fixed** (`capacitybuffer-fixed.yaml`) — a constant warm floor regardless of
  replica count. Useful for a guaranteed minimum.

Both are backed by **Spot VMs** (see the ComputeClass) to keep idle buffer cost
minimal.

## Key docs

- NAP: <https://cloud.google.com/kubernetes-engine/docs/how-to/node-auto-provisioning>
- Capacity buffer concept: <https://cloud.google.com/kubernetes-engine/docs/concepts/capacity-buffer>
- Configure capacity buffer: <https://cloud.google.com/kubernetes-engine/docs/how-to/configure-capacity-buffer>
- ComputeClasses: <https://cloud.google.com/kubernetes-engine/docs/concepts/about-compute-classes>
