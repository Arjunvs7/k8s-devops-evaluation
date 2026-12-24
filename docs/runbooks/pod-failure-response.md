# Runbook: Kubernetes Pod Failure Response

## 1. Purpose
Provide a standard procedure to investigate unhealthy AegisCloud application pods and restore service availability.

## 2. Check Pod Status
- kubectl get pods -n aegiscloud
- kubectl get deployment aegiscloud-api -n aegiscloud

## 3. Investigate an Unhealthy Pod
- kubectl describe pod <pod-name> -n aegiscloud
- kubectl logs <pod-name> -n aegiscloud
- kubectl logs <pod-name> -n aegiscloud --previous
- kubectl get events -n aegiscloud --sort-by=.lastTimestamp

## 4. Handle CrashLoopBackOff
1. Inspect pod events and container logs.
2. Check image, startup command, environment variables, and configuration.
3. Review resource requests and limits.
4. Check liveness and readiness probes.
5. Correct the underlying issue before restarting or redeploying.

## 5. Verify Application Recovery
- kubectl get pods -n aegiscloud
- kubectl rollout status deployment/aegiscloud-api -n aegiscloud
- Test: http://aegiscloud-api/health from inside the namespace.

Expected response: {"status":"healthy"}

## 6. Check Prometheus Alerts
- Review PodCrashLoopBackOff.
- Review PodNotReady.
- Review HighPodRestarts.
- Review HighNodeCPU.
- Confirm incident-related alerts clear after recovery.

## 7. Logs and Escalation
- Review application logs using Loki in Grafana Explore.
- Review metrics and alerts in Prometheus and Grafana.
- Preserve pod descriptions, events, and logs.
- Record incident timeline, impact, root cause, and corrective actions.
- Escalate if the issue persists.

## 8. Post-Recovery Checklist
- [ ] Application pods are Running and Ready.
- [ ] Deployment has the desired available replicas.
- [ ] Application health endpoint responds successfully.
- [ ] Incident-related alerts have cleared.
- [ ] Relevant logs and evidence are preserved.
- [ ] Incident report is updated.
