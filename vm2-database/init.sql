-- Base de datos Smart Network
-- Tabla principal de métricas de red

CREATE TABLE IF NOT EXISTS network_metrics (
    id SERIAL PRIMARY KEY,
    service_name VARCHAR(100) NOT NULL,
    latency_ms FLOAT,
    availability FLOAT,
    bandwidth_mbps FLOAT,
    timestamp TIMESTAMP DEFAULT NOW()
);

-- Tabla de eventos y alertas
CREATE TABLE IF NOT EXISTS network_events (
    id SERIAL PRIMARY KEY,
    event_type VARCHAR(50) NOT NULL,
    service_name VARCHAR(100),
    description TEXT,
    severity VARCHAR(20) DEFAULT 'info',
    timestamp TIMESTAMP DEFAULT NOW()
);

-- Tabla de nodos de red
CREATE TABLE IF NOT EXISTS network_nodes (
    id SERIAL PRIMARY KEY,
    node_name VARCHAR(100) NOT NULL,
    ip_address VARCHAR(20),
    status VARCHAR(20) DEFAULT 'online',
    last_seen TIMESTAMP DEFAULT NOW()
);

-- Datos iniciales de nodos
INSERT INTO network_nodes (node_name, ip_address, status) VALUES
    ('VM1-AppServer',  '192.168.56.10', 'online'),
    ('VM2-Database',   '192.168.56.11', 'online'),
    ('VM3-Monitoring', '192.168.56.12', 'online'),
    ('IoT-Simulator',  '192.168.56.1',  'online');

-- Datos de prueba
INSERT INTO network_metrics (service_name, latency_ms, availability, bandwidth_mbps) VALUES
    ('api-service',    12.5, 99.9, 100.0),
    ('postgresql',      3.2, 100.0, 50.0),
    ('mosquitto',       8.1, 99.8, 10.0),
    ('grafana',        45.0, 98.5, 20.0);

INSERT INTO network_events (event_type, service_name, description, severity) VALUES
    ('startup', 'api-service', 'Service started successfully', 'info'),
    ('startup', 'postgresql',  'Database initialized',         'info');
