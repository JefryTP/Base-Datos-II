CREATE OR REPLACE FUNCTION cargasegura.fn_calcular_prima(
    p_valor_asegurado NUMERIC,
    p_id_plan INTEGER
) RETURNS NUMERIC AS $$
DECLARE
    v_tasa NUMERIC;
    v_prima NUMERIC;
BEGIN
    SELECT tasa_prima INTO v_tasa
    FROM cargasegura.plan_cobertura
    WHERE id_plan = p_id_plan;
    
    IF v_tasa IS NULL THEN
        RETURN 0;
    END IF;
    
    v_prima := p_valor_asegurado * v_tasa;
    RETURN ROUND(v_prima, 2);
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE PROCEDURE cargasegura.sp_registrar_viaje(
    p_id_cliente INTEGER,
    p_id_transportista INTEGER,
    p_id_vehiculo INTEGER,
    p_origen VARCHAR,
    p_destino VARCHAR,
    p_fecha TIMESTAMP,
    p_costo NUMERIC
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO cargasegura.viaje_mudanza (
        id_cliente, id_transportista, id_vehiculo, origen, destino, fecha_programada, estado, costo_servicio
    ) VALUES (
        p_id_cliente, p_id_transportista, p_id_vehiculo, p_origen, p_destino, p_fecha, 'PROGRAMADO', p_costo
    );
END;
$$;

CREATE OR REPLACE PROCEDURE cargasegura.sp_actualizar_estado_reporte(
    p_id_reporte INTEGER,
    p_nuevo_estado VARCHAR
)
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE cargasegura.reporte_dano
    SET estado = p_nuevo_estado
    WHERE id_reporte = p_id_reporte;
END;
$$;

CREATE OR REPLACE FUNCTION cargasegura.fn_total_pagos_poliza(
    p_id_poliza INTEGER
) RETURNS NUMERIC AS $$
DECLARE
    v_total NUMERIC;
BEGIN
    SELECT COALESCE(SUM(monto), 0) INTO v_total
    FROM cargasegura.pago_prima
    WHERE id_poliza = p_id_poliza AND estado = 'PAGADO';
    
    RETURN v_total;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE PROCEDURE cargasegura.sp_registrar_calificacion(
    p_id_viaje INTEGER,
    p_puntaje SMALLINT,
    p_comentario VARCHAR
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO cargasegura.calificacion_servicio (id_viaje, puntaje, comentario, fecha)
    VALUES (p_id_viaje, p_puntaje, p_comentario, CURRENT_DATE);
    
    UPDATE cargasegura.viaje_mudanza
    SET estado = 'FINALIZADO'
    WHERE id_viaje = p_id_viaje;
END;
$$;