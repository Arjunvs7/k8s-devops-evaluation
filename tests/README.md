

# AegisCloud Failure Simulation Runbook



## Prerequisites



- Access to the k3s cluster.

- `kubectl` configured and working.

- Application namespace: `aegiscloud`.

- Prometheus and Grafana available in namespace `monitoring`.



## Scenario 1: Pod Self-Healing



**Script:** `simulate-pod-failure.sh`



Run:



```bash

chmod +x tests/simulate-pod-failure.sh

./tests/simulate-pod-failure.sh

```



**Expected result:**

- One application pod is deleted.

- Kubernetes creates a replacement pod.

- Deployment rollout completes successfully.

- Two application replicas return to Ready.



**Evidence to collect:**

- Pod status before and after deletion.

- Deployment availability.

- Application health endpoint response.



## Scenario 2: CrashLoopBackOff



**Script:** `simulate-crashloop.sh`



Run:



```bash

chmod +x tests/simulate-crashloop.sh

./tests/simulate-crashloop.sh

```



**Expected result:**

- A disposable `crash-test` pod is created.

- The container repeatedly exits.

- Kubernetes reports `CrashLoopBackOff`.

- Previous container logs are displayed.

- Prometheus alert evaluation is allowed.

- The test pod is deleted.



**Evidence to collect:**

- Pod status and restart count.

- `kubectl describe` output and previous container logs.

- `PodCrashLoopBackOff` alert in Prometheus.

- Grafana or Prometheus alert-state screenshot.

- Confirmation that the alert clears after cleanup.



## Safety and Cleanup



- Run only in the evaluation namespace.

- Do not delete the application Deployment or Kubernetes node.

- The pod failure simulation requires at least two ready replicas.

- The CrashLoopBackOff simulation uses a disposable pod named `crash-test`.



If the CrashLoopBackOff script exits before cleanup, run:



```bash

kubectl delete pod crash-test -n aegiscloud --ignore-not-found

```



## Incident Documentation



Record actual timestamps, detection, mitigation, recovery, alert evidence, logs, root cause, corrective actions, owner, and remediation timeline in the corresponding incident report.



Do not estimate historical incident timings. Record timestamps from each new simulation.



