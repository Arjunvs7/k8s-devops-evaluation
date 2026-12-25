# AegisCloud Prometheus Monitoring

## 1. Application Metrics Scraping

AegisCloud uses the Prometheus Operator ServiceMonitor.

- Configuration: `helm/aegiscloud/templates/servicemonitor.yaml`
- Resource: `ServiceMonitor/aegiscloud-api`
- Namespace: `aegiscloud`
- Service selector: `app=aegiscloud-api`
- Metrics endpoint: `/metrics`
- Scrape interval: 30 seconds
- Service port: `http`
- Discovery label: `release=monitoring`

Both application targets were verified as UP in Prometheus.

## 2. Application Metrics

| Metric | Description |
|---|---|
| `app_requests_total` | Total application requests |
| `app_request_latency_seconds_bucket` | Request latency histogram buckets |
| `app_request_latency_seconds_count` | Number of measured requests |
| `app_request_latency_seconds_sum` | Cumulative request latency |
| `python_gc_collections_total` | Python garbage collection metrics |

## 3. Recording Rules

Configuration: `monitoring/prometheus/recording-rules.yaml`

Resource: `PrometheusRule/aegiscloud-recording-rules`

Namespace: `monitoring`

Evaluation interval: 30 seconds.

| Recording rule | Purpose |
|---|---|
| `aegiscloud:pod_cpu_usage_cores:rate5m` | Pod CPU usage over five minutes |
| `aegiscloud:pod_memory_working_set_bytes` | Pod memory working set |
| `aegiscloud:pod_restarts:increase15m` | Pod restart increase over 15 minutes |
| `aegiscloud:node_cpu_usage_percent:rate5m` | Node CPU usage percentage over five minutes |

## 4. Alert Rules

Configuration: `monitoring/prometheus/alerts.yaml`

Rules cover high node CPU, Pod CrashLoopBackOff, high pod restarts, and pods not ready.

## 5. Verification Results

Verified on 25 December 2026:

- ServiceMonitor deployed through Helm.
- Helm release `aegiscloud` reached revision 9.
- Both application scrape targets reported UP.
- `app_requests_total` returned metrics from both replicas.
- All four recording rules loaded and reported healthy.
