# Incident 01: Kubernetes Pod Failure and Automatic Recovery

## Summary
A running AegisCloud application pod was manually deleted to simulate an unexpected pod failure. Kubernetes automatically recreated the pod through the Deployment's ReplicaSet controller.

## Environment
- Cluster: k3s single-node Kubernetes
- Namespace: aegiscloud
- Workload: aegiscloud-api
- Desired replicas: 2

## Impact
One application pod was temporarily unavailable during the simulation. The Deployment maintained the desired replica count by creating a replacement pod.

## Simulation Steps
1. Verified that the AegisCloud Deployment had two available replicas.
2. Deleted one application pod manually:
   `kubectl delete pod <pod-name> -n aegiscloud`
3. Observed Kubernetes create a replacement pod.
4. Verified both application pods returned to Running and Ready.
5. Checked the application health endpoint:
   `kubectl run app-health-check --rm -i --restart=Never --image=curlimages/curl:latest -n aegiscloud -- curl -sS http://aegiscloud-api/health`

## Observed Result
- Replacement pod was created automatically.
- Deployment returned to 2/2 available replicas.
- Both application pods reached 1/1 Ready.
- Application health endpoint returned `{"status":"healthy"}`.
- No application pod restarts were observed after recovery.

## Detection and Recovery
- Detection: Observed directly using `kubectl`.
- Recovery: Automatic Kubernetes ReplicaSet reconciliation.
- Exact detection and recovery timestamps were not recorded.
- No precise time-to-detection or recovery duration is claimed.

## Root Cause
The pod deletion was intentional as part of a controlled failure simulation. It was not an actual production failure.

## Corrective and Preventive Actions
- Maintain multiple application replicas.
- Use Kubernetes readiness and liveness probes.
- Monitor pod availability and restart counts.
- Keep resource requests and limits configured.
- Verify application health after pod replacement.

## Outcome
The Kubernetes self-healing mechanism successfully restored the desired replica count without manual pod recreation.
