-- KEYSPACE: cargasegura_telemetry
-- Script de creación de keyspace y tablas para Apache Cassandra

CREATE KEYSPACE IF NOT EXISTS cargasegura_telemetry
WITH replication = {
    'class': 'NetworkTopologyStrategy',
    'datacenter1': 2
};

USE cargasegura_telemetry;

CREATE TABLE IF NOT EXISTS tracking_vehiculo_por_poliza (
    poliza_id text,
    fecha_dia date,
    timestamp_evento timestamp,
    placa_vehiculo text,
    latitud double,
    longitud double,
    velocidad_kmh double,
    estado_carga text,
    PRIMARY KEY ((poliza_id, fecha_dia), timestamp_evento)
) WITH CLUSTERING ORDER BY (timestamp_evento DESC);

CREATE TABLE IF NOT EXISTS alertas_riesgo_ruta (
    distrito_actual text,
    nivel_severidad text,
    timestamp_alerta timestamp,
    alerta_id text,
    poliza_id text,
    descripcion text,
    estado_alerta text,
    PRIMARY KEY ((distrito_actual, nivel_severidad), timestamp_alerta)
) WITH CLUSTERING ORDER BY (timestamp_alerta DESC);

CREATE TABLE IF NOT EXISTS log_cotizaciones_instantaneas (
    distrito_origen text,
    anio_mes text,
    cotizacion_id text,
    cliente_id text,
    distrito_destino text,
    distancia_km double,
    monto_estimado decimal,
    fecha_cotizacion timestamp,
    PRIMARY KEY ((distrito_origen, anio_mes), cotizacion_id)
);
