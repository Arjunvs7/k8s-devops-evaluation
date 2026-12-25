\# AegisCloud — Kubernetes DevOps Evaluation



AegisCloud is a containerized Flask microservice deployed on a single-node \*\*k3s Kubernetes cluster\*\* running on AWS EC2. The project demonstrates containerization, Helm-based deployment, automated CI/CD with GitHub Actions, monitoring, centralized logging, alerting, and Kubernetes failure recovery.



\## 1. Project Objectives



- Provision and configure a Linux server with k3s.

- Containerize a Python Flask microservice using Docker.

- Deploy the application using Helm.

- Automate testing, image building, publishing, and deployment using GitHub Actions.

- Monitor application and cluster health using Prometheus and Grafana.

- Centralize container logs using Loki and Promtail.

- Configure Prometheus alert rules.

- Simulate failures and document recovery procedures.



\## 2. Architecture



```mermaid

flowchart TD

&#x20;   A\[Developer] --> B\[GitHub Repository]

&#x20;   B --> C\[GitHub Actions]

&#x20;   C --> D\[Run Python Tests]

&#x20;   D --> E\[Build Docker Image]

&#x20;   E --> F\[GitHub Container Registry]

&#x20;   F --> G\[Self-hosted EC2 Runner]

&#x20;   G --> H\[Helm Deployment]

&#x20;   H --> I\[k3s Kubernetes Cluster]

&#x20;   I --> J\[AegisCloud Flask Pods]

&#x20;   J --> K\[ClusterIP Service]

&#x20;   K --> L\[Traefik Ingress]



&#x20;   I --> M\[Prometheus]

&#x20;   M --> N\[Grafana]

&#x20;   I --> O\[Promtail]

&#x20;   O --> P\[Loki]

&#x20;   P --> N

```



\### Technology Stack



| Component | Technology |

|---|---|

| Cloud | AWS EC2 |

| Operating System | Ubuntu Server 24.04 LTS |

| Kubernetes | k3s |

| Containerization | Docker |

| Application | Python Flask |

| Package Management | Helm |

| CI/CD | GitHub Actions |

| Container Registry | GitHub Container Registry (GHCR) |

| Metrics | Prometheus |

| Dashboards | Grafana |

| Logging | Loki |

| Log Collection | Promtail |

| Ingress | Traefik |



\## 3. Infrastructure



The Kubernetes cluster runs on a single AWS EC2 instance.



| Configuration | Value |

|---|---|

| Region | eu-north-1 |

| Operating System | Ubuntu 24.04.5 LTS |

| Instance Type | m7i-flex.large |

| vCPU | 2 |

| RAM | 8 GiB |

| Root Storage | 48 GB |

| Kubernetes Distribution | k3s |

| Node Name | k8s-devops-server |



\*\*Infrastructure note:\*\* The evaluation's suggested target was 4 vCPU. A 2-vCPU, 8-GiB instance was used as a budget-conscious alternative.



\### Kubernetes Namespaces



| Namespace | Purpose |

|---|---|

| aegiscloud | Application deployment |

| monitoring | Prometheus, Grafana, Loki, and Promtail |



\## 4. Application



The application is a Python Flask microservice.



\### Application Endpoints



| Endpoint | Purpose |

|---|---|

| `/` | Application homepage |

| `/health` | Liveness and health check |

| `/ready` | Readiness check |

| `/api/status` | Application status |

| `/metrics` | Prometheus metrics |



\### Run Application Tests



From the `app` directory:



```bash

pip install -r requirements.txt

python -m pytest tests/ -v

```



\### Build Docker Image



```bash

docker build -t aegiscloud-api:latest ./app

```



The application container uses Gunicorn and runs as a non-root user.



\### Container Registry



Published image:



`ghcr.io/arjunvs7/aegiscloud-api`



Images are tagged with:

- `latest`

- Git commit SHA



The GHCR package is private and Kubernetes uses the `ghcr-secret` image pull secret.



\## 5. Kubernetes Deployment Using Helm



The Helm chart is located at:



`helm/aegiscloud/`



\### Chart Structure



```text

helm/

└── aegiscloud/

&#x20;   ├── Chart.yaml

&#x20;   ├── values.yaml

&#x20;   └── templates/

&#x20;       ├── configmap.yaml

&#x20;       ├── deployment.yaml

&#x20;       ├── ingress.yaml

&#x20;       └── service.yaml

```



\### Deployment Configuration



| Setting | Configuration |

|---|---|

| Replicas | 2 |

| Service Type | ClusterIP |

| Service Port | 80 |

| Container Port | 5000 |

| Ingress Controller | Traefik |

| Liveness Probe | `/health` |

| Readiness Probe | `/ready` |

| CPU Request | 100m |

| Memory Request | 128Mi |

| CPU Limit | 500m |

| Memory Limit | 256Mi |



\### Deploy Application



Run on the EC2 server:



```bash

helm upgrade --install aegiscloud ./helm/aegiscloud \\

&#x20; --namespace aegiscloud \\

&#x20; --create-namespace \\

&#x20; --set image.repository=ghcr.io/arjunvs7/aegiscloud-api \\

&#x20; --set image.tag=latest \\

&#x20; --wait

```



For production-style CI/CD deployment, the GitHub Actions workflow supplies the commit SHA as the image tag.



\### Verify Deployment



```bash

kubectl get pods -n aegiscloud

kubectl get deployments -n aegiscloud

kubectl get services -n aegiscloud

kubectl get ingress -n aegiscloud

kubectl rollout status deployment/aegiscloud-api -n aegiscloud

```



\### Application Health Check



```bash

kubectl run app-health-check --rm -i --restart=Never \\

&#x20; --image=curlimages/curl:latest \\

&#x20; -n aegiscloud -- \\

&#x20; curl -sS http://aegiscloud-api/health

```



Expected response:



```json

{"status":"healthy"}

```



\## 6. CI/CD Pipeline



The workflow is located at:



`.github/workflows/ci-cd.yaml`



\### Pipeline Stages



1\. Developer pushes code to the `main` branch.

2\. GitHub Actions checks out the repository.

3\. Python 3.12 is configured.

4\. Application dependencies are installed.

5\. Pytest runs the application tests.

6\. Docker Buildx builds the application image.

7\. The image is pushed to GHCR on pushes to `main`.

8\. A self-hosted GitHub Actions runner on EC2 executes the deployment.

9\. Helm upgrades the Kubernetes release.

10\. Kubernetes rollout status is verified.



\### Runner Configuration



- GitHub-hosted Ubuntu runner: testing and image building.

- EC2 self-hosted runner: Kubernetes deployment.

- Kubeconfig: `/home/ubuntu/.kube/config`.



\### Workflow Triggers



- Push to `main`: test, build, publish, and deploy.

- Pull request to `main`: test and build without publishing or deploying.



\### Image Tags



- `latest`

- `${GITHUB\_SHA}`



\## 7. Monitoring with Prometheus and Grafana



The kube-prometheus-stack Helm chart is installed in the `monitoring` namespace.



\### Prometheus



Prometheus collects Kubernetes and node metrics and evaluates the configured alert rules.



\### Custom Alert Rules



Configuration file:



`monitoring/prometheus/alerts.yaml`



| Alert | Condition | Evaluation Duration | Severity |

|---|---|---|---|

| HighNodeCPU | CPU usage above 80% | 5 minutes | Warning |

| PodCrashLoopBackOff | AegisCloud container in CrashLoopBackOff | 1 minute | Critical |

| HighPodRestarts | More than 2 restarts in 5 minutes | 1 minute | Warning |

| PodNotReady | AegisCloud pod remains unready | 5 minutes | Warning |



Apply the custom rules:



```bash

kubectl apply -f monitoring/prometheus/alerts.yaml

```



\### Grafana Dashboards



Three dashboards have been exported:



1\. `monitoring/grafana/dashboards/aegiscloud-kubernetes-monitoring.json`

2\. `monitoring/grafana/dashboards/aegiscloud-node-resource-monitoring.json`

3\. `monitoring/grafana/dashboards/aegiscloud-pod-health-monitoring.json`



Import them through Grafana's dashboard import interface.



The dashboards include node CPU, node memory, and AegisCloud pod restart monitoring.



\## 8. Centralized Logging with Loki and Promtail



\### Loki



Loki stores and indexes application logs.



Configuration:



`monitoring/loki/values.yaml`



Deployment configuration:

- SingleBinary mode.

- One replica.

- Filesystem-based storage.

- 5 GiB persistent volume.

- Authentication disabled for this internal lab deployment.



\### Promtail



Promtail collects Kubernetes container logs and forwards them to Loki.



Configuration:



`monitoring/promtail/values.yaml`



Loki push endpoint:



`http://loki:3100/loki/api/v1/push`



\### View Logs



Open Grafana Explore and select the Loki datasource.



Example LogQL query:



```logql

{namespace="aegiscloud"}

```



Filter application container logs:



```logql

{namespace="aegiscloud", container="aegiscloud-api"}

```



## 9. Failure Simulation and Recovery

Three controlled failure simulations were completed to validate Kubernetes self-healing, application monitoring, and node resource alerting.

### Incident 01 — Kubernetes Pod Failure

**Simulation:** Manually deleted one running AegisCloud application pod.

**Expected behavior:** Kubernetes ReplicaSet automatically creates a replacement pod.

**Observed result:**
- Replacement pod created automatically.
- Deployment returned to 2/2 available replicas.
- Both pods became Ready.
- Application health endpoint returned a healthy response.

**Incident report:** `docs/incidents/incident-01-pod-failure.md`

### Incident 02 — CrashLoopBackOff

**Simulation:** Created a disposable BusyBox pod that intentionally exited with status 1.

**Observed result:**
- Pod entered CrashLoopBackOff.
- Restart count increased.
- Prometheus custom PodCrashLoopBackOff and PodNotReady alerts detected the failure.
- Test pod was deleted.
- Custom alerts cleared after cleanup.
- Main AegisCloud application remained healthy.

**Incident report:** `docs/incidents/incident-02-crashloopbackoff.md`

### Incident 03 — High CPU Usage

**Simulation:** Deployed a temporary BusyBox CPU stress pod with a CPU limit of 1800m in the aegiscloud namespace.

**Observed result:**
- Node CPU utilization reached approximately 94–96%.
- Prometheus HighNodeCPU alert transitioned from pending to firing.
- Alert threshold: CPU usage above 80% for 5 minutes.
- Both AegisCloud application replicas remained healthy.
- Stress pod was deleted after alert verification.
- Node CPU usage returned to approximately 4%.

**Incident report:** `docs/incidents/incident-03-high-cpu.md`

### Failure Simulation Files

- `tests/simulate-pod-failure.sh`
- `tests/simulate-crashloop.sh`
- `tests/cpu-stress-pod.yaml`
- `tests/README.md`

### Failure Simulation Runbook

`docs/runbooks/pod-failure-response.md`

All three incident reports document the simulation, observed results, root-cause analysis, corrective actions, and ownership. Exact historical timestamps are identified where available; unrecorded timestamps and durations are not assumed.




## 10. Repository Structure

```text
k8s-devops-evaluation/
|
|-- .github/
|   `-- workflows/
|       `-- ci-cd.yaml
|
|-- app/
|   |-- src/
|   |   `-- main.py
|   |-- tests/
|   |   `-- test_app.py
|   |-- Dockerfile
|   |-- requirements.txt
|   `-- .dockerignore
|
|-- helm/
|   `-- aegiscloud/
|       |-- Chart.yaml
|       |-- values.yaml
|       `-- templates/
|           |-- configmap.yaml
|           |-- deployment.yaml
|           |-- ingress.yaml
|           |-- service.yaml
|           `-- servicemonitor.yaml
|
|-- monitoring/
|   |-- grafana/
|   |   `-- dashboards/
|   |-- loki/
|   |   `-- values.yaml
|   |-- prometheus/
|   |   |-- alerts.yaml
|   |   |-- recording-rules.yaml
|   |   `-- README.md
|   `-- promtail/
|       `-- values.yaml
|
|-- docs/
|   |-- architecture/
|   |-- incidents/
|   |   |-- incident-01-pod-failure.md
|   |   |-- incident-02-crashloopbackoff.md
|   |   `-- incident-03-high-cpu.md
|   |-- postmortems/
|   |-- runbooks/
|   |   `-- pod-failure-response.md
|   |-- screenshots/
|   `-- troubleshooting/
|
|-- tests/
|   |-- simulate-pod-failure.sh
|   |-- simulate-crashloop.sh
|   |-- cpu-stress-pod.yaml
|   `-- README.md
|
|-- .gitignore
`-- README.md
```





## 11. Security Considerations



- Kubernetes image pulls use a Kubernetes image pull secret.

- GitHub Actions uses the built-in `GITHUB_TOKEN` for GHCR authentication.

- Secrets and environment files are excluded through `.gitignore`.

- The application container runs as a non-root user.

- SSH access should remain restricted to authorized source IP addresses.

- Kubernetes resource requests and limits are configured.

- Liveness and readiness probes are enabled.

- Loki authentication is disabled in this internal lab setup; it should not be exposed publicly without appropriate access controls.

- Grafana credentials should be stored securely and rotated if exposed.



Do not commit private keys, kubeconfig files, registry credentials, or passwords to the repository.



\## 12. Troubleshooting Commands



\### Check Kubernetes Nodes



```bash

kubectl get nodes -o wide

```



\### Check Application Pods



```bash

kubectl get pods -n aegiscloud

```



\### Inspect Pod Events



```bash

kubectl describe pod <pod-name> -n aegiscloud

```



\### View Application Logs



```bash

kubectl logs <pod-name> -n aegiscloud

```



\### View Previous Container Logs



```bash

kubectl logs <pod-name> -n aegiscloud --previous

```



\### Check Monitoring Pods



```bash

kubectl get pods -n monitoring

```



\### Check Helm Releases



```bash

helm list -A

```



\## 13. Cleanup and Teardown



\*\*Warning:\*\* The following commands remove project resources. Use them only when you intend to tear down the lab.



Remove the application:



```bash

helm uninstall aegiscloud -n aegiscloud

```



Remove Promtail:



```bash

helm uninstall promtail -n monitoring

```



Remove Loki:



```bash

helm uninstall loki -n monitoring

```



Remove the monitoring stack:



```bash

helm uninstall monitoring -n monitoring

```



Delete the application namespace:



```bash

kubectl delete namespace aegiscloud

```



Delete the monitoring namespace only after removing the monitoring components:



```bash

kubectl delete namespace monitoring

```



These commands remove Kubernetes releases and namespaces. They do not terminate the AWS EC2 instance or necessarily delete persistent volumes and their data. Review remaining resources before terminating the EC2 instance.



## 14. Evidence and Screenshots

Project screenshots are stored in `docs/screenshots/`.

### Application and Kubernetes
- `01-aegiscloud-homepage.png` — Application homepage.
- `02-aegiscloud-health-check.png` — Application health endpoint.
- `03-aegiscloud-api-status.png` — API status endpoint.
- `04-aegiscloud-prometheus-metrics.png` — Application Prometheus metrics.
- `05-aegiscloud-helm-configmap.png` — Helm ConfigMap.

### Monitoring and Failure Simulation
- `06-grafana-kubernetes-monitoring.webp` — Kubernetes monitoring dashboard.
- `07-crashloop-simulation-start.png` — CrashLoopBackOff simulation.
- `08-crashloop-pod-status.png` — CrashLoopBackOff pod status.
- `09-prometheus-crashloop-alert-firing.png` — CrashLoopBackOff alert evidence.
- `10-prometheus-alert-cleared.png` — Alert cleared after cleanup.
- `11-grafana-loki-application-logs.png` — Loki application logs.
- `16-loki-crashloop-incident.png` — Loki log evidence showing the intentional CrashLoopBackOff failure message.


### High CPU Incident and Recovery
- `12-high-cpu-alert-history.png` — Prometheus HighNodeCPU alert history.
- `13-high-cpu-usage-and-recovery.png` — Prometheus node CPU usage and recovery.
- `14-grafana-node-cpu-recovery.png` — Grafana node CPU monitoring and recovery.
- `15-aegiscloud-pod-health.png` — Kubernetes application pod health.


These screenshots provide supporting evidence for application availability, Kubernetes recovery, Prometheus alerting, Grafana monitoring, and Loki log collection.


\## 15. Project Repository



GitHub:



https://github.com/Arjunvs7/k8s-devops-evaluation



\---



\*\*Project:\*\* AegisCloud — Kubernetes DevOps Evaluation  

\*\*Environment:\*\* AWS EC2, Ubuntu, k3s  

\*\*Focus:\*\* Containerization, Kubernetes, Helm, CI/CD, Monitoring, Logging, Alerting, and Failure Recovery

