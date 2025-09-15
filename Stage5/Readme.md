# 👁️ Stage 5 – Observability

---

## 🎯 Learning Objectives

- Understand **why observability is critical** in DevOps.
- Learn the **3 pillars**: logging, metrics, tracing.
- Add metrics endpoint to the app.
- Deploy monitoring stack (Prometheus + Grafana) to Kubernetes.
- Explore logs, metrics, dashboards.
- Recognize limitations → leads to Terraform (Stage 6).

---

## 📑 Course Content

**1 — Transition from CI/CD**

**"But… is it working?"**

*[Visual: pipeline auto-deploys app → question mark over running application]*

We've successfully automated our deployment pipeline, but now we face a new challenge: **How do we know the app is healthy in production?** 

CI/CD gets our code deployed, but observability tells us if it's working correctly for users.

---

**2 — What is Observability?**

**Observability = Ability to answer "what is happening inside the system" just by observing outputs**

**The 3 Pillars of Observability:**

- **Logs** → Detailed events and messages
  - What happened and when
  - Error messages and stack traces
  - Application behavior records

- **Metrics** → Numbers over time
  - Request rates, response times
  - Resource utilization
  - Business KPIs

- **Tracing** → Request flows through systems
  - End-to-end request paths
  - Performance bottlenecks
  - Service dependencies

*[Visual: Three pillars supporting observability with examples of each]*

---

**3 — Why Observability Matters**

**Critical Benefits:**

🔍 **Debugging Failures Quickly**
- Identify issues before users notice
- Root cause analysis with detailed context
- Faster incident resolution

📊 **Performance Monitoring**
- Track application performance over time
- Identify performance regressions
- Capacity planning and optimization

🚨 **Alerting & Incident Response**
- Proactive issue detection
- Automated alerting for critical metrics
- Faster response to production issues

📋 **Compliance & SLAs**
- Meet service level agreements
- Audit trails and compliance reporting
- Business metrics tracking

---

**4 — Observability Tools**

**Popular Tool Ecosystem:**

**Metrics Collection & Storage:**
- **Prometheus** → Time-series metrics database
- **InfluxDB** → High-performance time series database

**Visualization & Dashboards:**
- **Grafana** → Metrics visualization and alerting
- **Kibana** → Log analysis and visualization

**Logging:**
- **ELK Stack** (Elasticsearch, Logstash, Kibana)
- **Fluentd** → Log collection and forwarding

**Tracing:**
- **Jaeger** → Distributed tracing
- **OpenTelemetry** → Observability framework
- **Zipkin** → Distributed tracing system

---

**5 — Plan for Today**

**What We'll Accomplish:**

1. **Add Metrics Endpoint** → Instrument our app with Prometheus metrics
2. **Deploy Monitoring Stack** → Prometheus + Grafana in Kubernetes
3. **Configure Service Discovery** → Auto-discover app metrics
4. **Create Dashboards** → Visualize application metrics
5. **Explore Logs** → Understand application logging

This hands-on approach will demonstrate real observability in action.

---

---

## 🧑‍💻 Practice (Lab)

### **Step 1 — Add Metrics to App**

Modify `app.py` to include Prometheus metrics:

```python
from flask import Flask, jsonify
import os, socket
from prometheus_client import Counter, generate_latest, CONTENT_TYPE_LATEST

app = Flask(__name__)
REQUESTS = Counter("http_requests_total", "Total HTTP requests", ["method", "endpoint"])

@app.get("/healthz")
def healthz():
    return "ok", 200

@app.get("/")
def root():
    REQUESTS.labels(method="GET", endpoint="/").inc()
    return jsonify(
        message="Hello from Galaxy!",
        pod=socket.gethostname(),
        env=os.getenv("APP_NAME", "DevOps-Galaxy")
    )

@app.get("/metrics")
def metrics():
    return generate_latest(), 200, {"Content-Type": CONTENT_TYPE_LATEST}
```

Update `requirements.txt`:

```
flask==3.0.3
pytest==8.3.2
psycopg2-binary==2.9.9
prometheus-client==0.20.0
```

**Rebuild and push the image:**
```bash
docker build -t registry.gitlab.com/<group>/<project>/devops-galaxy:v2 .
docker push registry.gitlab.com/<group>/<project>/devops-galaxy:v2
```

### **Step 2 — Deploy Monitoring Stack**

**Install Helm (if not already installed):**
```bash
# macOS
brew install helm

# Linux
curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
```

**Deploy Prometheus and Grafana:**
```bash
# Add Prometheus Helm repository
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update

# Create monitoring namespace
kubectl create namespace monitoring

# Install kube-prometheus-stack
helm install monitoring prometheus-community/kube-prometheus-stack \
  --namespace monitoring \
  --set grafana.adminPassword=admin123
```

**Verify installation:**
```bash
kubectl get pods -n monitoring
kubectl get svc -n monitoring
```

### **Step 3 — Configure Service Discovery**

Create `k8s/servicemonitor.yaml`:

```yaml
apiVersion: monitoring.coreos.com/v1
kind: ServiceMonitor
metadata:
  name: galaxy-monitor
  namespace: monitoring
  labels:
    app: galaxy-web
spec:
  selector:
    matchLabels:
      app: galaxy-web
  endpoints:
    - port: http
      path: /metrics
      interval: 15s
```

Apply the ServiceMonitor:
```bash
kubectl apply -f k8s/servicemonitor.yaml
```

### **Step 4 — Access Grafana Dashboard**

**Port forward to Grafana:**
```bash
kubectl -n monitoring port-forward svc/monitoring-grafana 3000:80
```

**Access Grafana:**
- URL: `http://localhost:3000`
- Username: `admin`
- Password: `admin123` (or get from secret)

**Get password from secret:**
```bash
kubectl get secret monitoring-grafana -n monitoring -o jsonpath="{.data.admin-password}" | base64 -d
```

### **Step 5 — Explore Metrics**

**In Grafana:**
1. Go to **Explore** (compass icon)
2. Select **Prometheus** as data source
3. Query: `http_requests_total`
4. Generate some traffic: `curl http://localhost:8000/`
5. Watch metrics update in real-time

**Test metrics endpoint directly:**
```bash
kubectl port-forward svc/galaxy-web 8080:80
curl http://localhost:8080/metrics
```

---

## 🔬 Extra Experiments

### **Logging Exploration**

**View application logs:**
```bash
# Get pod name
kubectl get pods -l app=galaxy-web

# Follow logs
kubectl logs -f <pod-name>

# Generate traffic and watch logs
curl http://localhost:8080/
```

### **Advanced Metrics**

**Add more metrics to the app:**
```python
from prometheus_client import Counter, Histogram, Gauge

# Request duration histogram
REQUEST_DURATION = Histogram('http_request_duration_seconds', 'HTTP request duration')

# Active connections gauge
ACTIVE_CONNECTIONS = Gauge('http_active_connections', 'Active HTTP connections')

@app.get("/")
def root():
    with REQUEST_DURATION.time():
        REQUESTS.labels(method="GET", endpoint="/").inc()
        ACTIVE_CONNECTIONS.inc()
        try:
            return jsonify(
                message="Hello from Galaxy!",
                pod=socket.gethostname(),
                env=os.getenv("APP_NAME", "DevOps-Galaxy")
            )
        finally:
            ACTIVE_CONNECTIONS.dec()
```

### **Prometheus Queries**

**Useful Prometheus queries:**
```promql
# Request rate
rate(http_requests_total[5m])

# 95th percentile response time
histogram_quantile(0.95, rate(http_request_duration_seconds_bucket[5m]))

# Error rate
rate(http_requests_total{status=~"5.."}[5m])
```

### **Alerting (Optional)**

**Create a simple alert:**
```yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: galaxy-alerts
  namespace: monitoring
spec:
  groups:
  - name: galaxy.rules
    rules:
    - alert: HighRequestRate
      expr: rate(http_requests_total[5m]) > 10
      for: 1m
      labels:
        severity: warning
      annotations:
        summary: "High request rate detected"
```

---

## 🤔 Reflection Questions

**Key Questions to Consider:**
- Why is observability as important as deployment?
- What's the difference between metrics and logs?
- How would you monitor system health for real users?
- What metrics would you track for a production application?
- How does observability help with incident response?

👉 **Next Stage**: *We installed Prometheus manually → How do we automate infrastructure setup?*

---

## ✅ Stage 5 Deliverables

**Students now have:**
- Application instrumented with metrics
- Prometheus collecting metrics automatically
- Grafana dashboard showing live data
- Understanding of observability concepts
- Experience with monitoring tools

**Next Problem**: *Manual infrastructure setup is error-prone → need Infrastructure as Code*

---

## 📁 Files in this Stage

- [`app.py`](./app.py) - Flask app with Prometheus metrics
- [`requirements.txt`](./requirements.txt) - Updated dependencies with prometheus-client
- [`k8s/servicemonitor.yaml`](./k8s/servicemonitor.yaml) - ServiceMonitor for metrics discovery
- [`k8s/prometheus-rule.yaml`](./k8s/prometheus-rule.yaml) - Prometheus alerting rules
- [`setup-monitoring.sh`](./setup-monitoring.sh) - Monitoring stack setup script (Linux/Mac)
- [`setup-monitoring.bat`](./setup-monitoring.bat) - Monitoring stack setup script (Windows)
- [`test-metrics.sh`](./test-metrics.sh) - Test metrics collection (Linux/Mac)
- [`test-metrics.bat`](./test-metrics.bat) - Test metrics collection (Windows)

---

## 🚀 Quick Start

**Setup monitoring stack:**
```bash
# Linux/Mac
chmod +x setup-monitoring.sh
./setup-monitoring.sh

# Windows
setup-monitoring.bat
```

**Test metrics:**
```bash
# Linux/Mac
chmod +x test-metrics.sh
./test-metrics.sh

# Windows
test-metrics.bat
```

**Access Grafana:**
```bash
kubectl -n monitoring port-forward svc/monitoring-grafana 3000:80
# Open http://localhost:3000 (admin/admin123)
```
