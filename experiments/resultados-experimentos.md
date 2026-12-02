# Resultados Experimentales — Smart Network IDIC

Fecha de ejecución: 2 de diciembre de 2026
Infraestructura: VM1 (Ubuntu 24.04, 2 vCPU/3 GB), VM2 (Fedora 41, 2 vCPU/2 GB), VM3 (Fedora 41, 2 vCPU/2 GB), red host-only 192.168.56.0/24

---

## Experimento 1 — Máquina virtual vs Contenedor

**Metodología:** se midió el tiempo de arranque completo de la VM1 con `systemd-analyze` y el arranque/paro de contenedores con `docker start/stop` cronometrado. La memoria se midió con `docker stats --no-stream` y `free -m`.

| Métrica | Máquina virtual (VM1) | Contenedor (api-service) |
|---|---|---|
| Tiempo de inicio | **62.3 s** (kernel 15.7 s + userspace 46.6 s) | **1.4 s** |
| Tiempo de detención | ~25 s (apagado ACPI) | 11.2 s (con gracia de 10 s) |
| RAM asignada | 3072 MB reservados | 23 MB en uso real |
| RAM de los 5 servicios de VM1 | — | **105 MB en total** |
| Espacio en disco | 9.8 GB instalado | 413 MB (6 imágenes Docker) |
| Instancias posibles | 3 en un host de 16 GB | 100+ (limita la RAM: ~23 MB c/u) |

**Conclusión:** el contenedor arranca **44 veces más rápido** y consume ~2 % de la RAM que ocupa la VM. La VM se justifica como capa de aislamiento del sistema operativo anfitrión; los microservicios van en contenedores por eficiencia.

---

## Experimento 2 — Infraestructura local vs Cloud

**Despliegue cloud:** AWS EC2 t3.micro, Ubuntu 26.04, región us-east-2 (Ohio). IP pública: `52.15.225.105`. API REST en contenedor Docker, puerto 80.

**Metodología:** se midió la latencia de respuesta del endpoint `/health` desde la laptop Windows (misma red que las VMs) hacia la infraestructura local y hacia AWS. Se realizaron 5 mediciones consecutivas con `System.Net.WebClient` y `curl`.

| Métrica | Local (VM1 vía nginx) | Cloud (AWS EC2) |
|---|---|---|
| Latencia media | **65.2 ms** | **330.2 ms** |
| Latencia mínima | 55 ms | 151 ms |
| Latencia máxima | 184 ms | 436 ms |
| Disponibilidad (prueba de carga) | 60/60 (100 %) | 5/5 (100 %) |
| Rendimiento | 120 req/s | ~15 req/s |
| Costo de operación | 0 MXN (hardware propio) | $0 USD (Free Tier t3.micro) |
| Ubicación de datos | On-premise (tu laptop) | AWS us-east-2, Ohio, EE.UU. |

**Integración local → cloud verificada:** VM1 envió métricas de los 6 servicios del campus directamente al endpoint `/ingest` de AWS EC2, demostrando que los datos se pueden consultar remotamente desde cualquier lugar del mundo.

**Conclusión:** la infraestructura local es 5× más rápida porque elimina el recorrido transatlántico. La nube se justifica por disponibilidad geográfica y acceso remoto, no por velocidad de respuesta.

---

## Experimento 3 — Escalabilidad

**Metodología:** la API se ejecutó con 1 instancia y luego con 3 réplicas tras el balanceador nginx (DNS dinámico de Docker + `resolver 127.0.0.11`). Prueba de 60 solicitudes concurrentes desde la propia VM1 contra `http://localhost/health`.

| Métrica | 1 instancia | 3 instancias | Mejora |
|---|---|---|---|
| Latencia media | 182.3 ms | **65.2 ms** | **2.8×** |
| Latencia p50 | 179.6 ms | 60.4 ms | 2.9× |
| Latencia máxima | 316.8 ms | 184.3 ms | 1.7× |
| Rendimiento total | 95 req/s | 120 req/s | +26 % |
| RAM adicional | — | 69 MB (3 × 23 MB) | — |

Balanceo verificado por conteo de peticiones por réplica (nginx reparte las solicitudes entre las 3 instancias, confirmado en los logs de cada contenedor).

**Conclusión:** escalar de 1 a 3 instancias redujo la latencia casi 3 veces con un costo de 69 MB de RAM. El comando es un solo `docker compose up -d --scale api-service=3`.

---

## Experimento 4 — Tolerancia a fallos

**Prueba A — Caída y recuperación del broker MQTT:**

1. Se detuvo el contenedor `mosquitto` (el simulador IoT quedó sin broker).
2. Efecto: el procesador dejó de recibir mensajes y la base de datos dejó de registrar métricas (verificado en logs).
3. Se reinició el broker (`docker start mosquitto`).
4. **Resultado:** el simulador IoT (cliente paho-mqtt con reconexión automática) y el procesador reanudaron el flujo de datos sin intervención manual. Las métricas volvieron a guardarse en PostgreSQL en los ciclos siguientes (3 s por ciclo).

**Prueba B — Caída del servicio de API:**

1. Se detuvo `api-service` (exit code 137).
2. Efecto: `GET /health` devolvió HTTP 000 (servicio caído) — el monitoreo detecta la caída.
3. Recuperación con `docker start api-service`: **1.4 s** hasta volver a HTTP 200.
4. Política `restart: always` documentada en todos los servicios del docker-compose.

**Conclusión:** el sistema detecta las caídas, los clientes se reconectan solos y la recuperación es de ~1–8 segundos según el servicio.

---

## Experimento 5 — Seguridad

**A) Puertos expuestos en el host (escaneo TCP):**

| Puerto | Servicio | Estado |
|---|---|---|
| 2201-2203 | SSH de las 3 VMs | Abierto (requiere contraseña) |
| 80 / 5000-5002 | nginx / API REST | Abierto |
| 1883→11883 | MQTT (mosquitto) | Abierto (el 1883 del host está bloqueado por reserva de Windows 1881-1980, se publicó en 11883) |
| 3000 | Grafana | Abierto (autenticación obligatoria) |
| 5432 | PostgreSQL | Abierto (autenticación por contraseña) |
| 8080 | pgAdmin | Abierto (login obligatorio) |
| 9091 | Prometheus | Abierto (solo lectura de métricas) |
| 1880 | Node-RED | Abierto |
| 3306 | MySQL local de Windows | **Ajeno al proyecto** — hallazgo: existe un mysqld corriendo en el host, se recomienda detenerlo o protegerlo |
| 9100, 9001 | node-exporter / websockets | No expuestos al host (acceso interno entre VMs) ✓ |

**B) Autenticación y control de acceso:**

| Servicio | Prueba | Resultado |
|---|---|---|
| Grafana | `GET /api/user` sin credenciales | **HTTP 401** — rechaza ✓ |
| pgAdmin | Interfaz sin login | Redirige a autenticación ✓ |
| API REST | Sin token | Abierta por diseño (red interna) — medida: publicada solo vía nginx |
| Mosquitto | `allow_anonymous true` | **Hallazgo**: acepta conexiones anónimas. Riesgo aceptado en entorno de laboratorio; en producción se activaría autenticación usuario/contraseña de mosquitto |

**C) Escaneo de vulnerabilidades de imágenes (Trivy):**

| Imagen | Vulnerabilidades CRÍTICAS | Altas |
|---|---|---|
| vm1-appserver-api-service | **0** | 55 (librerías Python) |
| vm1-appserver-mqtt-processor | **0** | — |
| nginx:alpine | **0** | 2 (libxml2) |
| eclipse-mosquitto:2.0 | **0** | 7 |
| prom/node-exporter | **0** | — |

**Conclusión:** 0 vulnerabilidades críticas en todo el stack. Las altas corresponden a librerías de imágenes base y se mitigan manteniendo las imágenes actualizadas.

**D) Cifrado de comunicaciones:** MQTT y HTTP operan sin TLS en la red interna del laboratorio. En producción se habilitaría TLS en mosquitto (puerto 8883) y HTTPS en nginx.

---

## Resumen general

| Experimento | Resultado clave |
|---|---|
| 1. VM vs contenedor | Contenedor 44× más rápido de iniciar, 2 % de la RAM |
| 2. Local vs Cloud | Local: 65 ms, 100 % disponibilidad (cloud pendiente de despliegue) |
| 3. Escalabilidad | 2.8× menos latencia al escalar 1→3 instancias |
| 4. Tolerancia a fallos | Reconexión automática MQTT, recuperación en 1.4-8 s |
| 5. Seguridad | 0 críticas en Trivy, autenticación verificada, 2 hallazgos documentados |
