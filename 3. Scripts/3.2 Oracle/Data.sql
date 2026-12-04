INSERT INTO aseguradora (ruc, razon_social, correo_contacto) VALUES ('20100041953', 'Rimac Seguros', 'mudanzas@rimac.com.pe');
INSERT INTO aseguradora (ruc, razon_social, correo_contacto) VALUES ('20332970411', 'Pacifico Seguros', 'carga@pacifico.com.pe');
INSERT INTO plan_cobertura (nombre, monto_cobertura_max, tasa_prima, descripcion) VALUES ('Plan Basico', 5000, 0.0150, 'Cobertura estandar urbana');
INSERT INTO plan_cobertura (nombre, monto_cobertura_max, tasa_prima, descripcion) VALUES ('Plan Total', 15000, 0.0250, 'Cobertura contra todo riesgo');

BEGIN
  FOR i IN 1..500 LOOP
    INSERT INTO poliza_por_viaje (id_viaje, id_aseguradora, id_plan, nro_poliza, valor_asegurado, prima, fecha_emision)
    VALUES (i, MOD(i, 2) + 1, MOD(i, 2) + 1, 'POL-2026-' || LPAD(i, 5, '0'), 4000 + (i * 10), 80 + i,
            TIMESTAMP '2026-01-10 09:00:00' + NUMTODSINTERVAL(i * 12, 'HOUR'));

    INSERT INTO pago_prima (id_poliza, metodo, monto)
    VALUES (i, 'YAPE_PLIN', 80 + i);

    INSERT INTO reporte_dano (id_viaje, id_poliza, tipo_evento, descripcion)
    VALUES (i, i, 'DANO', 'Incidencia reportada en traslado #' || i);

    INSERT INTO dano_detalle (id_reporte, id_item, monto_reclamado)
    VALUES (i, i, 350 + MOD(i, 500));

    INSERT INTO liquidacion_siniestro (id_reporte, monto_liquidado, ajustador)
    VALUES (i, 300 + MOD(i, 400), 'Carlos Mendoza');
  END LOOP;
  COMMIT;
END;
/