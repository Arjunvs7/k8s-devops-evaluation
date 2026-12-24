import logging
import os
import time

from flask import Flask, jsonify
from prometheus_client import (
    Counter,
    Histogram,
    generate_latest,
    CONTENT_TYPE_LATEST
)
from flask import Response

app = Flask(__name__)

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

REQUEST_COUNT = Counter(
    "app_requests_total",
    "Total HTTP requests",
    ["method", "endpoint", "status"]
)

REQUEST_LATENCY = Histogram(
    "app_request_latency_seconds",
    "HTTP request latency"
)

START_TIME = time.time()


@app.before_request
def before_request():
    from flask import g
    g.start_time = time.time()


@app.after_request
def after_request(response):
    from flask import request, g

    duration = time.time() - g.start_time

    REQUEST_COUNT.labels(
        request.method,
        request.endpoint or "unknown",
        response.status_code
    ).inc()

    REQUEST_LATENCY.observe(duration)

    return response


@app.route("/")
def home():
    logger.info("Homepage accessed")

    return jsonify({
        "application": "AegisCloud",
        "message": "DevOps microservice is running",
        "version": os.getenv("APP_VERSION", "1.0.0")
    })


@app.route("/health")
def health():
    return jsonify({"status": "healthy"}), 200


@app.route("/ready")
def ready():
    return jsonify({"status": "ready"}), 200


@app.route("/api/status")
def status():
    return jsonify({
        "service": "AegisCloud API",
        "status": "operational",
        "uptime_seconds": round(time.time() - START_TIME, 2)
    })


@app.route("/metrics")
def metrics():
    return Response(
        generate_latest(),
        mimetype=CONTENT_TYPE_LATEST
    )


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)