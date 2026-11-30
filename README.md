# Smart Network IDIC
## Infraestructura Distribuida Inteligente en la Nube

Módulo: **Smart Network** - Monitoreo de disponibilidad de servicios y red

---

## Estructura del proyecto

```
smart-network-idic/
├── vm1-appserver/          # Ubuntu Server 24.04
│   ├── docker-compose.yml
│   ├── api-service/        # API REST Flask
│   ├── mqtt-processor/     # Procesador de mensajes MQTT
│   ├── mosquitto/          # Broker MQTT
│   └── nginx/              # Proxy inverso
├── vm2-database/           # Debian 13
│   ├── docker-compose.yml
│   └── init.sql            # Schema de base de datos
├── vm3-monitoring/         # Fedora Server 41
│   ├── docker-compose.yml
│   ├── prometheus/         # Configuracion de Prometheus
│   └── grafana/            # Dashboards y datasources
├── iot-simulator/          # Simulador IoT en Python
├── cloud/                  # Scripts de despliegue en Cloud
├── docs/                   # Documentacion
└── experiments/            # Resultados experimentales
```

## Tecnologías utilizadas

| Área | Tecnología |
|---|---|
| Virtualización | VirtualBox 7.2 |
| SO VMs | Ubuntu Server, Debian, Fedora |
| Contenedores | Docker + Docker Compose |
| API | Python Flask |
| Base de datos | PostgreSQL 16 |
| Mensajería IoT | Eclipse Mosquitto (MQTT) |
| Monitoreo | Prometheus + Grafana |
| Flujos IoT | Node-RED |
| Proxy | Nginx |
| Cloud | Oracle Cloud Infrastructure |
| CI/CD | GitHub Actions |

## Acceso a servicios

| Servicio | URL | Credenciales |
|---|---|---|
| API REST | http://192.168.56.10 | - |
| pgAdmin | http://192.168.56.11:8080 | admin@smartnetwork.com / Admin1234 |
| Grafana | http://192.168.56.12:3000 | admin / Admin1234 |
| Prometheus | http://192.168.56.12:9090 | - |
| Node-RED | http://192.168.56.12:1880 | - |

## Cómo ejecutar

### VM1 - App Server
```bash
cd vm1-appserver
docker compose up -d
```

### VM2 - Database
```bash
cd vm2-database
docker compose up -d
```

### VM3 - Monitoring
```bash
cd vm3-monitoring
docker compose up -d
```

### Simulador IoT (Windows)
```bash
cd iot-simulator
pip install -r requirements.txt
python network_sensor.py
```
