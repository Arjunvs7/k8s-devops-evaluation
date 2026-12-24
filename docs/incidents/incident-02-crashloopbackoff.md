# Incident 02: CrashLoopBackOff Detection and Alert Recovery

## Summary
A disposable test pod was deployed in the AegisCloud namespace with a command that intentionally exited with a failure status. This simulated a container crash and triggered Prometheus alerts.

## Environment
- Cluster: k3s single-node Kubernetes
- Namespace: aegiscloud
- Test pod: crash-test
- Monitoring: Prometheus and kube-state-metrics
- Alerting: kube-prometheus-stack

## Impact
The test pod repeatedly exited and entered CrashLoopBackOff. The production AegisCloud application deployment was not modified and remained healthy.

## Simulation Steps
1. Created a disposable pod that intentionally exits with status 1:
   `kubectl run crash-test --image=busybox:1.36 -n aegiscloud --restart=Always -- /bin/sh -c "exit 1"`
2. Observed the pod enter CrashLoopBackOff and its restart count increase.
3. Queried the Prometheus alerts API.
4. Verified that the custom PodCrashLoopBackOff and PodNotReady alerts entered the firing state.
5. Deleted the test pod:
   `kubectl delete pod crash-test -n aegiscloud`
6. Verified that only the two AegisCloud application pods remained and both were Running and Ready.
7. Queried Prometheus again and confirmed the custom test alerts had cleared.

## Alert Evidence
The Prometheus API returned the following results during the simulation:

| Alert | Severity | Observed state |
|---|---|---|
| PodCrashLoopBackOff | critical | Firing |
| PodNotReady | warning | Firing |
| KubePodCrashLooping | warning | Pending |
| KubePodNotReady | warning | Pending |

The custom PodCrashLoopBackOff alert became firing at:
`2026-12-24T18:27:03.62390367Z`

The custom PodNotReady alert became firing at:
`2026-12-24T18:20:03.62390367Z`

After deleting the test pod and allowing Prometheus to refresh, the custom PodCrashLoopBackOff and PodNotReady alerts no longer appeared in the alerts response.

## Detection and Recovery
- Detection: Prometheus evaluated the CrashLoopBackOff metric and fired the custom alert.
- Alert evaluation duration: The custom CrashLoopBackOff rule uses a 1-minute `for` duration.
- Recovery: The disposable test pod was deleted.
- Verification: Both application pods were Running and Ready, and the two custom test alerts had cleared.
- Exact incident start and cleanup timestamps were not recorded, so no precise end-to-end detection or recovery duration is claimed.

## Root Cause
The failure was intentional. The test container executed `exit 1`, causing repeated container termination and CrashLoopBackOff.

## Corrective and Preventive Actions
- Investigate container logs and exit codes when CrashLoopBackOff is detected.
- Verify image, command, environment variables, configuration, and resource limits.
- Configure Prometheus alerts for CrashLoopBackOff and pod readiness.
- Use Kubernetes readiness and liveness probes.
- Remove disposable test workloads after simulations.
- Verify application availability after recovery.

## Outcome
Prometheus successfully detected the simulated CrashLoopBackOff condition. The custom alerts fired and cleared after cleanup. The main AegisCloud application remained healthy throughout the test.
