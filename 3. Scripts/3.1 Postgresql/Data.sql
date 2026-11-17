DO $$
DECLARE
    i INTEGER;
    v_id_cliente INTEGER;
    v_id_transp INTEGER;
    v_id_vehiculo INTEGER;
    v_id_aseg INTEGER;
    v_id_plan INTEGER;
    v_id_viaje INTEGER;
    v_id_poliza INTEGER;
BEGIN

    INSERT INTO transportista_mudanza (ruc, razon_social, correo, telefono, calificacion_prom, estado)
    VALUES ('20601112221', 'Mudanzas Express Lima SAC', 'contacto@expresslima.pe', '999111222', 4.8, 'ACTIVO')
    ON CONFLICT (ruc) DO NOTHING;
    SELECT id_transportista INTO v_id_transp FROM transportista_mudanza LIMIT 1;

    INSERT INTO vehiculo_mudanza (id_transportista, placa, tipo, capacidad_m3, estado)
    VALUES (v_id_transp, 'ABC-123', 'FURGON', 15.50, 'DISPONIBLE')
    ON CONFLICT (placa) DO NOTHING;
    SELECT id_vehiculo INTO v_id_vehiculo FROM vehiculo_mudanza LIMIT 1;

    INSERT INTO aseguradora (ruc, razon_social, correo_contacto, estado)
    VALUES ('20100047218', 'Pacífico Seguros Carga', 'siniestros@pacifico.com.pe', 'ACTIVO')
    ON CONFLICT (ruc) DO NOTHING;
    SELECT id_aseguradora INTO v_id_aseg FROM aseguradora LIMIT 1;

    INSERT INTO plan_cobertura (nombre, monto_cobertura_max, tasa_prima, descripcion)
    VALUES ('Plan Urbano Básico', 10000.00, 0.0250, 'Cobertura estándar contra robo y choque')
    ON CONFLICT (nombre) DO NOTHING;
    SELECT id_plan INTO v_id_plan FROM plan_cobertura LIMIT 1;

    FOR i IN 1..500 LOOP
        INSERT INTO usuario_cliente (dni_ruc, nombres, correo, telefono, nse, estado)
        VALUES (
            LPAD((70000000 + i)::TEXT, 8, '0'),
            'Cliente Prueba ' || i,
            'cliente' || i || '@correo.com',
            '987' || LPAD(i::TEXT, 6, '0'),
            CASE WHEN i % 2 = 0 THEN 'B' ELSE 'C' END,
            'ACTIVO'
        ) RETURNING id_cliente INTO v_id_cliente;

        INSERT INTO viaje_mudanza (id_cliente, id_transportista, id_vehiculo, origen, destino, fecha_programada, estado, costo_servicio)
        VALUES (
            v_id_cliente,
            v_id_transp,
            v_id_vehiculo,
            'Distrito Origen ' || (i % 15 + 1),
            'Distrito Destino ' || (i % 20 + 1),
            CURRENT_TIMESTAMP - (i || ' hours')::INTERVAL,
            'FINALIZADO',
            120.00 + (i % 80)
        ) RETURNING id_viaje INTO v_id_viaje;

        INSERT INTO inventario_foto (id_viaje, url_foto, tomada_por)
        VALUES (
            v_id_viaje,
            'https://storage.cargasegura.pe/evidencias/viaje_' || v_id_viaje || '.jpg',
            CASE WHEN i % 3 = 0 THEN 'TRANSPORTISTA' ELSE 'CLIENTE' END
        );

        INSERT INTO poliza_por_viaje (id_viaje, id_aseguradora, id_plan, nro_poliza, valor_asegurado, prima, estado)
        VALUES (
            v_id_viaje,
            v_id_aseg,
            v_id_plan,
            'POL-2026-' || LPAD(i::TEXT, 6, '0'),
            3500.00 + (i * 10),
            ROUND((3500.00 + (i * 10)) * 0.025, 2),
            'VIGENTE'
        ) RETURNING id_poliza INTO v_id_poliza;

        INSERT INTO pago_prima (id_poliza, metodo, monto, estado)
        VALUES (
            v_id_poliza,
            CASE WHEN i % 3 = 0 THEN 'TARJETA' WHEN i % 3 = 1 THEN 'BILLETERA_DIGITAL' ELSE 'TRANSFERENCIA' END,
            ROUND((3500.00 + (i * 10)) * 0.025, 2),
            'PAGADO'
        );
    END LOOP;
END $$;