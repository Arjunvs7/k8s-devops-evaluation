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



## 9. Restart or Recover Deployment

Check the deployment:

`kubectl get deployment aegiscloud-api -n aegiscloud`

Restart the deployment when a restart is appropriate:

`kubectl rollout restart deployment/aegiscloud-api -n aegiscloud`

Verify recovery:

`kubectl rollout status deployment/aegiscloud-api -n aegiscloud`

`kubectl get pods -n aegiscloud`

## 10. Scale Application Replicas

Scale up:

`kubectl scale deployment/aegiscloud-api --replicas=3 -n aegiscloud`

Verify:

`kubectl get deployment aegiscloud-api -n aegiscloud`

Restore the normal replica count:

`kubectl scale deployment/aegiscloud-api --replicas=2 -n aegiscloud`

## 11. Rollback Deployment

Check rollout history:

`kubectl rollout history deployment/aegiscloud-api -n aegiscloud`

Rollback to the previous revision:

`kubectl rollout undo deployment/aegiscloud-api -n aegiscloud`

Verify:

`kubectl rollout status deployment/aegiscloud-api -n aegiscloud`

## 12. Failover and Node Recovery

This project uses a single-node k3s cluster, so automatic node-level failover to another node is not available.

For node failure:

1. Check node status:
   `kubectl get nodes -o wide`
2. Inspect node conditions:
   `kubectl describe node k8s-devops-server`
3. Restore the failed EC2 instance or k3s service.
4. Verify node readiness.
5. Verify application pod availability and health.

For production environments, use a multi-node Kubernetes cluster with redundant worker nodes to support node-level failover.
