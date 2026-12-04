SELECT timestamp_evento, placa_vehiculo, latitud, longitud, velocidad_kmh, estado_carga
FROM cargasegura_telemetry.tracking_vehiculo_por_poliza
WHERE poliza_id = '1001' AND fecha_dia = '2026-11-14' LIMIT 20;

SELECT * FROM cargasegura_telemetry.alertas_riesgo_ruta
WHERE distrito_actual = 'Ate' AND nivel_severidad = 'ALTA' LIMIT 20;