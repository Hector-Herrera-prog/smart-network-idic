# IDIC - Smart Network Module
## Documento de Arquitectura

### 1. Descripción del Módulo
El módulo Smart Network monitorea en tiempo real la disponibilidad, latencia y estado 
de todos los servicios de red del Smart Campus universitario.

### 2. Arquitectura por Capas

#### Capa 1 - Virtualización
| VM | SO | IP | Rol |
|---|---|---|---|
| VM1-AppServer | Ubuntu Server 24.04 | 192.168.56.10 | Aplicaciones y MQTT |
| VM2-Database | Debian 13 | 192.168.56.11 | Base de datos |
| VM3-Monitoring | Fedora Server 41 | 192.168.56.12 | Monitoreo y dashboard |

#### Capa 2 - Contenedores
| Contenedor | VM | Puerto | Función |
|---|---|---|---|
| api-service | VM1 | 5000 | API REST principal |
| mosquitto | VM1 | 1883 | Broker MQTT |
| mqtt-processor | VM1 | - | Procesa mensajes IoT |
| nginx | VM1 | 80 | Proxy inverso |
| postgresql | VM2 | 5432 | Base de datos |
| pgadmin | VM2 | 8080 | Admin de DB |
| prometheus | VM3 | 9090 | Recolector de métricas |
| grafana | VM3 | 3000 | Dashboard visual |
| node-red | VM3 | 1880 | Flujos IoT |

#### Capa 3 - Cloud
- Proveedor: Oracle Cloud Infrastructure (Free Tier)
- Instancia: VM.Standard.A1.Flex (ARM)
- Servicios desplegados: API REST + Nginx

#### Capa 4 - IoT
- Simulador Python que genera métricas de red cada 3 segundos
- Protocolo: MQTT
- Broker: Eclipse Mosquitto
- Tópicos: smartcampus/network/{servicio}

### 3. Flujo de datos
1. Simulador IoT genera métricas de red
2. Publica vía MQTT al broker Mosquitto (VM1)
3. mqtt-processor recibe y guarda en PostgreSQL (VM2)
4. Prometheus scraping métricas de todos los servicios (VM3)
5. Grafana visualiza en dashboard en tiempo real (VM3)

### 4. Credenciales del sistema
- Usuario VMs: admin / Admin1234
- PostgreSQL: admin / Admin1234
- Grafana: admin / Admin1234
- pgAdmin: admin@smartnetwork.com / Admin1234
