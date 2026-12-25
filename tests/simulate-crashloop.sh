#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="aegiscloud"
POD="crash-test"

if kubectl get pod "$POD" -n "$NAMESPACE" >/dev/null 2>&1; then
  echo "ERROR: $POD already exists. Inspect or remove it before running."
  exit 1
fi

echo "[$(date -Is)] Creating controlled CrashLoopBackOff simulation"

kubectl run "$POD" \
  --image=busybox:1.36 \
  --namespace="$NAMESPACE" \
  --restart=Always \
  --command -- /bin/sh -c "echo 'Intentional test failure'; exit 1"

echo "[$(date -Is)] Waiting for CrashLoopBackOff"

for i in $(seq 1 60); do
  REASON=$(kubectl get pod "$POD" -n "$NAMESPACE" \
    -o jsonpath='{.status.containerStatuses[0].state.waiting.reason}' 2>/dev/null || true)

  if [[ "$REASON" == "CrashLoopBackOff" ]]; then
    break
  fi

  sleep 2
done

if [[ "${REASON:-}" != "CrashLoopBackOff" ]]; then
  echo "ERROR: CrashLoopBackOff was not observed within 120 seconds."
  kubectl describe pod "$POD" -n "$NAMESPACE"
  exit 1
fi

echo "[$(date -Is)] CrashLoopBackOff detected"
kubectl get pod "$POD" -n "$NAMESPACE"
kubectl describe pod "$POD" -n "$NAMESPACE"

echo "[$(date -Is)] Previous container logs"
kubectl logs "$POD" -n "$NAMESPACE" --previous || true

echo "[$(date -Is)] Allowing time for Prometheus alert evaluation"
sleep 75

echo "[$(date -Is)] Final pod status"
kubectl get pod "$POD" -n "$NAMESPACE"

echo "[$(date -Is)] Removing test pod"
kubectl delete pod "$POD" -n "$NAMESPACE"

echo "[$(date -Is)] Simulation completed"
