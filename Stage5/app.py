from flask import Flask, jsonify
import os, socket
from prometheus_client import Counter, Histogram, Gauge, generate_latest, CONTENT_TYPE_LATEST

app = Flask(__name__)

# Prometheus metrics
REQUESTS = Counter("http_requests_total", "Total HTTP requests", ["method", "endpoint"])
REQUEST_DURATION = Histogram('http_request_duration_seconds', 'HTTP request duration', ["method", "endpoint"])
ACTIVE_CONNECTIONS = Gauge('http_active_connections', 'Active HTTP connections')

@app.get("/healthz")
def healthz():
    REQUESTS.labels(method="GET", endpoint="/healthz").inc()
    return "ok", 200

@app.get("/")
def root():
    with REQUEST_DURATION.labels(method="GET", endpoint="/").time():
        REQUESTS.labels(method="GET", endpoint="/").inc()
        ACTIVE_CONNECTIONS.inc()
        try:
            return jsonify(
                message="Hello from Galaxy!",
                pod=socket.gethostname(),
                env=os.getenv("APP_NAME", "DevOps-Galaxy"),
                metrics_available=True
            )
        finally:
            ACTIVE_CONNECTIONS.dec()

@app.get("/metrics")
def metrics():
    REQUESTS.labels(method="GET", endpoint="/metrics").inc()
    return generate_latest(), 200, {"Content-Type": CONTENT_TYPE_LATEST}

@app.get("/whoami")
def whoami():
    REQUESTS.labels(method="GET", endpoint="/whoami").inc()
    return jsonify({"pod": socket.gethostname()})

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000)
