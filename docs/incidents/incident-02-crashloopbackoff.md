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

## Root Cause Analysis — 5 Whys

1. **Why did the test pod enter CrashLoopBackOff?**  
   Because its container repeatedly exited with status 1.

2. **Why did the container exit with status 1?**  
   Because the simulation deliberately executed `exit 1`.

3. **Why did Kubernetes restart the container?**  
   Because the pod was configured with `restartPolicy: Always`.

4. **Why did Prometheus detect the failure?**  
   Because kube-state-metrics exposed the container waiting reason, which matched the custom Prometheus alert expression.

5. **Why is this alert useful?**  
   Because it helps operators identify repeatedly failing containers and investigate them before they affect application availability.

**Root cause conclusion:** This was an intentional failure simulation. The test pod was removed after verification, the custom alerts cleared, and the main AegisCloud application remained healthy.

## Additional Recovery Verification — 24 December 2026

A second controlled simulation was performed to capture additional monitoring evidence.

### Alert Detection
- The test pod entered CrashLoopBackOff.
- Prometheus confirmed the custom `PodCrashLoopBackOff` alert state as `firing`.
- Alert severity: critical.
- Namespace: aegiscloud.
- Test pod: crash-test.

### Cleanup and Recovery
- Deleted the disposable crash-test pod.
- Verified both AegisCloud application pods were Running and Ready.
- Both application pods had zero restarts.
- Queried Prometheus using:
  `ALERTS{alertname="PodCrashLoopBackOff"}`
- Prometheus returned an empty result vector (`[]`), confirming the custom alert series had cleared.

### Evidence
- `docs/screenshots/08-crashloop-pod-status.png`
- `docs/screenshots/09-prometheus-crashloop-alert-firing.png`
- `docs/screenshots/10-prometheus-alert-cleared.png`

**Outcome:** The custom alert successfully detected the simulated failure and cleared after the test workload was removed.

## Loki Log Evidence — 25 December 2026

Loki successfully collected the log generated by the disposable CrashLoopBackOff test container.

**LogQL query:**

`{namespace="aegiscloud", pod="crash-test"}`

**Captured log details:**

| Field | Observed value |
|---|---|
| Timestamp | 2026-12-25 13:28:19.923 |
| Namespace | aegiscloud |
| Pod | crash-test |
| Container | crash-test |
| Node | k8s-devops-server |
| Stream | stdout |
| Log message | Intentional test failure |

**Evidence screenshot:**

`docs/screenshots/16-loki-crashloop-incident.png`

**Result:** Loki successfully collected and indexed the intentional failure message from the test container. This confirms incident-specific log collection alongside the Prometheus alert evidence.
## Ownership and Remediation Timeline

**Responsible owner:** Project Operator

| Corrective action | Status | Owner | Timeline |
|---|---|---|---|
| Configure CrashLoopBackOff Prometheus alert | Implemented and verified | Project Operator | Completed |
| Configure pod readiness monitoring | Implemented and verified | Project Operator | Completed |
| Investigate container logs and exit codes | Documented in response procedure | Project Operator | During incident response |
| Verify application health after cleanup | Verified during simulation | Project Operator | After each simulation |
| Review alert behaviour and monitoring evidence | Ongoing | Project Operator | Periodic review |

**Follow-up:** Continue monitoring CrashLoopBackOff and pod readiness alerts. Capture container logs and alert evidence during future simulations.

**Timeline note:** The recorded `activeAt` values represent alert activation times, not confirmed incident start times. Exact incident start and cleanup timestamps were not recorded, so no end-to-end detection or recovery duration is claimed.