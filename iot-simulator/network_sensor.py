import os
import paho.mqtt.client as mqtt
from paho.mqtt.enums import CallbackAPIVersion
import json
import time
import random
import logging

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# Puerto 11883 en el host (Windows reserva el rango 1881-1980,
# por lo que el NAT de VirtualBox publica MQTT ahi)
MQTT_BROKER = os.environ.get("MQTT_HOST", "127.0.0.1")
MQTT_PORT   = int(os.environ.get("MQTT_PORT", 11883))
INTERVAL    = 3  # segundos entre envios

SERVICES = ["api-service", "postgresql", "mosquitto", "grafana", "nginx", "node-red"]

def generate_metric(service):
    # Simula metricas reales de red
    base_latency = {
        "api-service": 12,
        "postgresql":   3,
        "mosquitto":    8,
        "grafana":     45,
        "nginx":        5,
        "node-red":    20,
    }
    latency      = base_latency.get(service, 10) + random.uniform(-2, 5)
    availability = round(random.uniform(97.0, 100.0), 2)
    bandwidth    = round(random.uniform(10.0, 150.0), 2)

    return {
        "service":      service,
        "latency":      round(latency, 2),
        "availability": availability,
        "bandwidth":    bandwidth,
        "timestamp":    time.time()
    }

def on_connect(client, userdata, flags, reason_code, properties=None):
    if reason_code == 0:
        logger.info("Conectado al broker MQTT")
    else:
        logger.error(f"Error de conexion: {reason_code}")

client = mqtt.Client(callback_api_version=CallbackAPIVersion.VERSION2, client_id="iot-simulator")
client.on_connect = on_connect

logger.info(f"Conectando a {MQTT_BROKER}:{MQTT_PORT}...")
client.connect(MQTT_BROKER, MQTT_PORT, 60)
client.loop_start()

logger.info("Iniciando simulacion de sensores de red...")
try:
    while True:
        for service in SERVICES:
            metric = generate_metric(service)
            topic  = f"smartcampus/network/{service}"
            payload = json.dumps(metric)
            client.publish(topic, payload)
            logger.info(f"Publicado [{topic}]: {payload}")
        time.sleep(INTERVAL)
except KeyboardInterrupt:
    logger.info("Simulador detenido")
    client.loop_stop()
    client.disconnect()
