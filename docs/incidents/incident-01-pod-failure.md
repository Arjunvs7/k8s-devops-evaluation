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

## Root Cause Analysis — 5 Whys

1. **Why was an application pod unavailable?**  
   Because the pod was manually deleted during the failure simulation.

2. **Why did deleting the pod not permanently reduce application capacity?**  
   Because the Deployment manages the desired number of replicas.

3. **Why was a replacement pod created automatically?**  
   Because the ReplicaSet controller continuously reconciles the actual state with the desired state.

4. **Why could the application continue serving requests during recovery?**  
   Because the deployment maintained two replicas, allowing the other pod to remain available.

5. **Why is this self-healing mechanism important?**  
   Because it helps maintain application availability when individual pods fail.

**Root cause conclusion:** This was an intentional failure simulation, not an accidental production incident. Kubernetes behaved as expected and restored the desired replica count automatically.

## Ownership and Remediation Timeline

**Responsible owner:** Project Operator

| Corrective action | Status | Owner | Timeline |
|---|---|---|---|
| Maintain two application replicas | Implemented | Project Operator | Completed |
| Configure readiness and liveness probes | Implemented | Project Operator | Completed |
| Monitor pod availability and restarts | Configured | Project Operator | Ongoing |
| Verify application health after pod replacement | Included in runbook | Project Operator | During each incident response |

**Follow-up:** Continue monitoring replica availability and periodically test Kubernetes self-healing behaviour.

**Timeline note:** Exact historical detection and recovery timestamps were not captured during this simulation.