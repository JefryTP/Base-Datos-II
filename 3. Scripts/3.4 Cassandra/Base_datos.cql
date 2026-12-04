REATE KEYSPACE IF NOT EXISTS cargasegura_telemetry
WITH replication = {'class': 'NetworkTopologyStrategy', 'datacenter1': 2};

USE cargasegura_telemetry;

CREATE TABLE IF NOT EXISTS tracking_vehiculo_por_poliza (
    poliza_id TEXT,
    fecha_dia DATE,
    timestamp_evento TIMESTAMP,
    placa_vehiculo TEXT,
    latitud DOUBLE,
    longitud DOUBLE,
    velocidad_kmh DOUBLE,
    estado_carga TEXT,
    PRIMARY KEY ((poliza_id, fecha_dia), timestamp_evento)
) WITH CLUSTERING ORDER BY (timestamp_evento DESC);

CREATE TABLE IF NOT EXISTS alertas_riesgo_ruta (
    distrito_actual TEXT,
    nivel_severidad TEXT,
    timestamp_alerta TIMESTAMP,
    alerta_id UUID,
    poliza_id TEXT,
    descripcion TEXT,
    estado_alerta TEXT,
    PRIMARY KEY ((distrito_actual, nivel_severidad), timestamp_alerta)
) WITH CLUSTERING ORDER BY (timestamp_alerta DESC);

CREATE TABLE IF NOT EXISTS log_cotizaciones_instantaneas (
    distrito_origen TEXT,
    anio_mes TEXT,
    cotizacion_id TIMEUUID,
    cliente_id INT,
    distrito_destino TEXT,
    fecha_cotizacion TIMESTAMP,
    valor_estimado DECIMAL,
    prima_cotizada DECIMAL,
    PRIMARY KEY ((distrito_origen, anio_mes), cotizacion_id)
);