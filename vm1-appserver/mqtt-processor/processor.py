import paho.mqtt.client as mqtt
import psycopg2
import json
import os
import time
import logging

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

MQTT_BROKER = os.getenv("MQTT_BROKER", "mosquitto")
MQTT_PORT = int(os.getenv("MQTT_PORT", 1883))
DB_HOST = os.getenv("DB_HOST", "localhost")
DB_PORT = int(os.getenv("DB_PORT", 5432))
DB_NAME = os.getenv("DB_NAME", "smartnetwork")
DB_USER = os.getenv("DB_USER", "admin")
DB_PASSWORD = os.getenv("DB_PASSWORD", "Admin1234")

def get_db():
    return psycopg2.connect(
        host=DB_HOST, port=DB_PORT,
        dbname=DB_NAME, user=DB_USER, password=DB_PASSWORD
    )

def save_metric(data):
    try:
        conn = get_db()
        cur = conn.cursor()
        cur.execute("""
            INSERT INTO network_metrics 
            (service_name, latency_ms, availability, bandwidth_mbps, timestamp)
            VALUES (%s, %s, %s, %s, NOW())
        """, (
            data.get("service"),
            data.get("latency"),
            data.get("availability"),
            data.get("bandwidth")
        ))
        conn.commit()
        cur.close()
        conn.close()
        logger.info(f"Metric saved: {data}")
    except Exception as e:
        logger.error(f"DB Error: {e}")

def on_connect(client, userdata, flags, rc):
    logger.info(f"Connected to MQTT broker with code {rc}")
    client.subscribe("smartcampus/network/#")

def on_message(client, userdata, msg):
    try:
        data = json.loads(msg.payload.decode())
        logger.info(f"Received: {msg.topic} -> {data}")
        save_metric(data)
    except Exception as e:
        logger.error(f"Error processing message: {e}")

client = mqtt.Client()
client.on_connect = on_connect
client.on_message = on_message

logger.info(f"Connecting to MQTT broker at {MQTT_BROKER}:{MQTT_PORT}")
client.connect(MQTT_BROKER, MQTT_PORT, 60)
client.loop_forever()
