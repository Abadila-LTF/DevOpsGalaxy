# 🚀 E-Commerce Galaxy - Service Template
# This is a starter template for building microservices

from flask import Flask, jsonify, request
import os
import logging
from prometheus_client import Counter, Histogram, generate_latest, CONTENT_TYPE_LATEST
import time

# Initialize Flask app
app = Flask(__name__)

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# Prometheus metrics
REQUEST_COUNT = Counter('http_requests_total', 'Total HTTP requests', ['method', 'endpoint', 'status'])
REQUEST_DURATION = Histogram('http_request_duration_seconds', 'HTTP request duration', ['method', 'endpoint'])

# Database configuration (you'll need to implement this)
DATABASE_URL = os.getenv('DATABASE_URL', 'postgresql://user:password@localhost:5432/dbname')

# TODO: Implement database connection
# TODO: Implement your service-specific models
# TODO: Implement your service-specific routes

@app.before_request
def before_request():
    request.start_time = time.time()

@app.after_request
def after_request(response):
    # Record metrics
    duration = time.time() - request.start_time
    REQUEST_DURATION.labels(
        method=request.method,
        endpoint=request.endpoint
    ).observe(duration)
    
    REQUEST_COUNT.labels(
        method=request.method,
        endpoint=request.endpoint,
        status=response.status_code
    ).inc()
    
    return response

@app.route('/healthz')
def health_check():
    """Health check endpoint for Kubernetes"""
    # TODO: Add actual health checks (database connectivity, etc.)
    return jsonify({
        'status': 'healthy',
        'service': os.getenv('SERVICE_NAME', 'unknown'),
        'version': os.getenv('SERVICE_VERSION', '1.0.0')
    }), 200

@app.route('/metrics')
def metrics():
    """Prometheus metrics endpoint"""
    return generate_latest(), 200, {'Content-Type': CONTENT_TYPE_LATEST}

@app.route('/')
def root():
    """Root endpoint"""
    return jsonify({
        'message': f'Welcome to {os.getenv("SERVICE_NAME", "E-Commerce Service")}',
        'version': os.getenv('SERVICE_VERSION', '1.0.0'),
        'endpoints': {
            'health': '/healthz',
            'metrics': '/metrics',
            'api': '/api/v1'
        }
    })

# TODO: Add your service-specific routes here
# Example:
# @app.route('/api/v1/items', methods=['GET'])
# def get_items():
#     # Implement your logic here
#     pass

if __name__ == '__main__':
    port = int(os.getenv('PORT', 8000))
    app.run(host='0.0.0.0', port=port, debug=os.getenv('DEBUG', 'False').lower() == 'true')
