from flask import Flask, jsonify
import psycopg2
import os
import time

app = Flask(__name__)

def get_db():
    return psycopg2.connect(
        host=os.getenv("DB_HOST", "localhost"),
        port=os.getenv("DB_PORT", 5432),
        dbname=os.getenv("DB_NAME", "smartnetwork"),
        user=os.getenv("DB_USER", "admin"),
        password=os.getenv("DB_PASSWORD", "Admin1234")
    )

@app.route("/")
def index():
    return jsonify({
        "service": "Smart Network API",
        "status": "online",
        "version": "1.0"
    })

@app.route("/health")
def health():
    return jsonify({"status": "healthy", "timestamp": time.time()})

@app.route("/metrics")
def metrics():
    try:
        conn = get_db()
        cur = conn.cursor()
        cur.execute("SELECT * FROM network_metrics ORDER BY timestamp DESC LIMIT 10")
        rows = cur.fetchall()
        cur.close()
        conn.close()
        return jsonify({"metrics": rows, "count": len(rows)})
    except Exception as e:
        return jsonify({"error": str(e)}), 500

@app.route("/services")
def services():
    services_status = [
        {"name": "api-service",     "status": "online",  "ip": "172.20.0.2"},
        {"name": "mosquitto",       "status": "online",  "ip": "172.20.0.3"},
        {"name": "mqtt-processor",  "status": "online",  "ip": "172.20.0.4"},
        {"name": "postgresql",      "status": "online",  "ip": "192.168.56.11"},
        {"name": "prometheus",      "status": "online",  "ip": "192.168.56.12"},
        {"name": "grafana",         "status": "online",  "ip": "192.168.56.12"},
    ]
    return jsonify({"services": services_status})

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=False)
