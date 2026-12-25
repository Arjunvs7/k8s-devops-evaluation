#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="aegiscloud"
DEPLOYMENT="aegiscloud-api"

echo "[$(date -Is)] Starting pod self-healing simulation"

READY=$(kubectl get deployment "$DEPLOYMENT" -n "$NAMESPACE" -o jsonpath='{.status.readyReplicas}')
DESIRED=$(kubectl get deployment "$DEPLOYMENT" -n "$NAMESPACE" -o jsonpath='{.spec.replicas}')

if [[ "${READY:-0}" -lt 2 || "$READY" -ne "$DESIRED" ]]; then
  echo "ERROR: At least two ready replicas are required."
  exit 1
fi

POD=$(kubectl get pods -n "$NAMESPACE" -l app=aegiscloud-api -o jsonpath='{.items[0].metadata.name}')

echo "[$(date -Is)] Deleting one pod: $POD"
kubectl delete pod "$POD" -n "$NAMESPACE"

echo "[$(date -Is)] Waiting for deployment recovery"
kubectl rollout status deployment/"$DEPLOYMENT" -n "$NAMESPACE" --timeout=180s

echo "[$(date -Is)] Final pod status"
kubectl get pods -n "$NAMESPACE" -l app=aegiscloud-api

echo "[$(date -Is)] Simulation completed"
