-- 1. Sebastián Omonte — Función: fn_valor_total_inventario
CREATE OR REPLACE FUNCTION cargasegura.fn_valor_total_inventario(
    p_id_viaje INTEGER
) RETURNS NUMERIC AS $$
DECLARE
    v_total NUMERIC;
BEGIN
    SELECT COALESCE(SUM(i.valor_declarado), 0) INTO v_total
    FROM cargasegura.item_inventario i
    JOIN cargasegura.inventario_foto f ON f.id_foto = i.id_foto
    WHERE f.id_viaje = p_id_viaje;
    RETURN v_total;
END;
$$ LANGUAGE plpgsql;

SELECT cargasegura.fn_valor_total_inventario(1) AS valor_total_inventario;

-- 2. Cristian Cajahuanca — Procedimiento: sp_registrar_viaje
CREATE OR REPLACE PROCEDURE cargasegura.sp_registrar_viaje(
    p_id_cliente INTEGER, p_id_transportista INTEGER, p_id_vehiculo INTEGER,
    p_origen VARCHAR, p_destino VARCHAR, p_fecha TIMESTAMP, p_costo NUMERIC
)
LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO cargasegura.viaje_mudanza (
        id_cliente, id_transportista, id_vehiculo, origen, destino,
        fecha_programada, estado, costo_servicio
    ) VALUES (
        p_id_cliente, p_id_transportista, p_id_vehiculo, p_origen, p_destino,
        p_fecha, 'PROGRAMADO', p_costo
    );
END;
$$;

CALL cargasegura.sp_registrar_viaje(1, 1, 1, 'Ate', 'Miraflores', '2026-11-20 10:00:00', 180.00);

-- 3. Jefri Tuncar — Procedimiento: sp_actualizar_estado_vehiculo
CREATE OR REPLACE PROCEDURE cargasegura.sp_actualizar_estado_vehiculo(
    p_id_vehiculo INTEGER, p_nuevo_estado VARCHAR
)
LANGUAGE plpgsql AS $$
BEGIN
    UPDATE cargasegura.vehiculo_mudanza
    SET estado = p_nuevo_estado
    WHERE id_vehiculo = p_id_vehiculo;
END;
$$;

CALL cargasegura.sp_actualizar_estado_vehiculo(1, 'EN_SERVICIO');

-- 4. Jhery Morales — Función: fn_total_viajes_cliente
CREATE OR REPLACE FUNCTION cargasegura.fn_total_viajes_cliente(
    p_id_cliente INTEGER
) RETURNS INTEGER AS $$
DECLARE
    v_cantidad INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_cantidad
    FROM cargasegura.viaje_mudanza
    WHERE id_cliente = p_id_cliente;
    RETURN v_cantidad;
END;
$$ LANGUAGE plpgsql;

SELECT cargasegura.fn_total_viajes_cliente(1) AS total_viajes;

-- 5. José Martínez — Procedimiento: sp_registrar_calificacion
CREATE OR REPLACE PROCEDURE cargasegura.sp_registrar_calificacion(
    p_id_viaje INTEGER, p_puntaje SMALLINT, p_comentario VARCHAR
)
LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO cargasegura.calificacion_servicio (id_viaje, puntaje, comentario, fecha)
    VALUES (p_id_viaje, p_puntaje, p_comentario, CURRENT_DATE);
    UPDATE cargasegura.viaje_mudanza
    SET estado = 'FINALIZADO'
    WHERE id_viaje = p_id_viaje;
END;
$$;

CALL cargasegura.sp_registrar_calificacion(2, 5::SMALLINT, 'Excelente servicio y puntualidad');