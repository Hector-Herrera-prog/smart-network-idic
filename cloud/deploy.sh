#!/bin/bash
# Script de despliegue en Oracle Cloud / AWS
# Smart Network IDIC - Cloud Layer

echo "=== Desplegando Smart Network en Cloud ==="

# Actualizar sistema
sudo apt update && sudo apt upgrade -y

# Instalar Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER

# Instalar Docker Compose
sudo apt install docker-compose-plugin -y

# Crear directorio del proyecto
mkdir -p ~/smart-network-cloud
cd ~/smart-network-cloud

# Crear docker-compose para cloud
cat > docker-compose.yml << 'EOF'
version: '3.8'

services:
  api-service:
    image: python:3.11-slim
    container_name: api-cloud
    ports:
      - "5000:5000"
    environment:
      - DB_HOST=localhost
      - DB_PORT=5432
      - DB_NAME=smartnetwork
      - DB_USER=admin
      - DB_PASSWORD=Admin1234
    restart: always

  nginx:
    image: nginx:alpine
    container_name: nginx-cloud
    ports:
      - "80:80"
      - "443:443"
    restart: always
EOF

echo "=== Levantando servicios en Cloud ==="
docker compose up -d

echo "=== Servicios desplegados ==="
docker compose ps
