#!/bin/bash
# Despliegue de la API REST en Oracle Cloud (VM.Standard.E2.1.Micro, Free Tier)
# Smart Network IDIC - Capa Cloud
# Se ejecuta en la instancia Ubuntu 22.04/24.04 de OCI tras crearla.

set -e
echo "=== Desplegando Smart Network API en Oracle Cloud ==="

# 1. Actualizar e instalar Docker
sudo apt update -qq
curl -fsSL https://get.docker.com | sudo sh
sudo usermod -aG docker $USER

# 2. Estructura del servicio
mkdir -p ~/smart-network-cloud/api-service
cd ~/smart-network-cloud

cat > api-service/app.py << 'PYEOF'
import sqlite3, time, json, os
from flask import Flask, jsonify, request

# En la nube usamos SQLite local para no depender de la BD on-premise:
# demostramos el servicio espejo autonomo y la API de consulta remota.
DB = os.environ.get("DB_PATH", "/data/metrics.db")

app = Flask(__name__)

def init_db():
    os.makedirs("/data", exist_ok=True)
    c = sqlite3.connect(DB)
    c.execute("""CREATE TABLE IF NOT EXISTS network_metrics (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        service TEXT, latency REAL, availability REAL,
        bandwidth REAL, source TEXT, timestamp TEXT)""")
    c.commit(); c.close()

init_db()

@app.route("/")
def index():
    return jsonify({"service": "Smart Network API - CLOUD (Oracle OCI)",
                    "status": "online", "location": "oracle-cloud",
                    "version": "1.0", "time": time.time()})

@app.route("/health")
def health():
    return jsonify({"status": "healthy", "timestamp": time.time(),
                    "region": "cloud"})

@app.route("/metrics", methods=["GET"])
def metrics():
    limit = int(request.args.get("limit", 20))
    c = sqlite3.connect(DB)
    rows = c.execute("SELECT service, latency, availability, bandwidth, source, timestamp "
                     "FROM network_metrics ORDER BY id DESC LIMIT ?", (limit,)).fetchall()
    c.close()
    return jsonify({"metrics": rows, "count": len(rows)})

@app.route("/ingest", methods=["POST"])
def ingest():
    # Recibe metricas del campus (la infra local las envia hacia la nube)
    data = request.get_json()
    c = sqlite3.connect(DB)
    c.execute("INSERT INTO network_metrics (service, latency, availability, bandwidth, source, timestamp) "
              "VALUES (?,?,?,?,?,datetime('now'))",
              (data.get("service"), data.get("latency"), data.get("availability"),
               data.get("bandwidth"), data.get("source", "on-premise")))
    c.commit(); c.close()
    return jsonify({"saved": True}), 201

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
PYEOF

echo "flask" > api-service/requirements.txt

cat > api-service/Dockerfile << 'DEOF'
FROM python:3.11-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app.py .
VOLUME /data
EXPOSE 5000
CMD ["python", "app.py"]
DEOF

cat > docker-compose.yml << 'CEOF'
version: '3.8'
services:
  api-cloud:
    build: ./api-service
    container_name: api-cloud
    ports:
      - "80:5000"
    volumes:
      - /data:/data
    restart: always
CEOF

# 3. Levantar
sudo docker compose up -d --build
sleep 3
sudo docker compose ps

echo ""
echo "=== Desplegado. Prueba: curl http://<IP-PUBLICA>/health ==="
