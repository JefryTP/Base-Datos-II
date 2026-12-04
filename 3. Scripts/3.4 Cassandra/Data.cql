INSERT INTO tracking_vehiculo_por_poliza (poliza_id, fecha_dia, timestamp_evento, placa_vehiculo, latitud, longitud, velocidad_kmh, estado_carga)
VALUES ('1001', '2026-11-14', '2026-11-14 10:15:00+0000', 'ABC-001', -12.0264, -76.9189, 42.5, 'EN_RUTA');

INSERT INTO alertas_riesgo_ruta (distrito_actual, nivel_severidad, timestamp_alerta, alerta_id, poliza_id, descripcion, estado_alerta)
VALUES ('Ate', 'ALTA', '2026-11-14 10:20:00+0000', uuid(), '1001', 'Desvio brusco en Carretera Central', 'ACTIVA');

INSERT INTO log_cotizaciones_instantaneas (distrito_origen, anio_mes, cotizacion_id, cliente_id, distrito_destino, fecha_cotizacion, valor_estimado, prima_cotizada)
VALUES ('Ate', '2026-11', now(), 1, 'Miraflores', '2026-11-14 09:00:00+0000', 4500.00, 67.50);