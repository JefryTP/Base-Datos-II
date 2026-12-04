-- 1. Sebastián Omonte — Función: fn_calcular_prima
CREATE OR REPLACE FUNCTION fn_calcular_prima(
    p_valor_asegurado IN NUMBER, p_id_plan IN NUMBER
) RETURN NUMBER IS
    v_tasa NUMBER; v_prima NUMBER;
BEGIN
    SELECT tasa_prima INTO v_tasa FROM plan_cobertura WHERE id_plan = p_id_plan;
    v_prima := p_valor_asegurado * v_tasa;
    RETURN ROUND(v_prima, 2);
EXCEPTION WHEN NO_DATA_FOUND THEN RETURN 0;
END fn_calcular_prima;
/

SELECT fn_calcular_prima(5000, 1) AS prima_calculada FROM DUAL;

-- 2. Cristian Cajahuanca — Procedimiento: sp_registrar_liquidacion
CREATE OR REPLACE PROCEDURE sp_registrar_liquidacion(
    p_id_reporte IN NUMBER, p_monto_liquidado IN NUMBER, p_ajustador IN VARCHAR2
) IS
BEGIN
    INSERT INTO liquidacion_siniestro (id_reporte, monto_liquidado, fecha_liquidacion, ajustador, estado)
    VALUES (p_id_reporte, p_monto_liquidado, SYSTIMESTAMP, p_ajustador, 'PAGADA');
    UPDATE reporte_dano SET estado = 'APROBADO' WHERE id_reporte = p_id_reporte;
    COMMIT;
END sp_registrar_liquidacion;
/

EXEC sp_registrar_liquidacion(2, 450.00, 'Carlos Mendoza');

-- 3. Jefri Tuncar — Procedimiento: sp_actualizar_estado_reporte
CREATE OR REPLACE PROCEDURE sp_actualizar_estado_reporte(
    p_id_reporte IN NUMBER, p_nuevo_estado IN VARCHAR2
) IS
BEGIN
    UPDATE reporte_dano SET estado = p_nuevo_estado WHERE id_reporte = p_id_reporte;
    COMMIT;
END sp_actualizar_estado_reporte;
/

EXEC sp_actualizar_estado_reporte(1, 'APROBADO');

-- 4. Jhery Morales — Función: fn_total_pagos_poliza
CREATE OR REPLACE FUNCTION fn_total_pagos_poliza(
    p_id_poliza IN NUMBER
) RETURN NUMBER IS
    v_total NUMBER;
BEGIN
    SELECT NVL(SUM(monto), 0) INTO v_total FROM pago_prima
    WHERE id_poliza = p_id_poliza AND estado = 'PAGADO';
    RETURN v_total;
EXCEPTION WHEN NO_DATA_FOUND THEN RETURN 0;
END fn_total_pagos_poliza;
/

SELECT fn_total_pagos_poliza(1) AS total_pagado FROM DUAL;

-- 5. José Martínez — Función: fn_total_reclamado_reporte
CREATE OR REPLACE FUNCTION fn_total_reclamado_reporte(
    p_id_reporte IN NUMBER
) RETURN NUMBER IS
    v_total NUMBER;
BEGIN
    SELECT NVL(SUM(monto_reclamado), 0) INTO v_total
    FROM dano_detalle WHERE id_reporte = p_id_reporte;
    RETURN v_total;
EXCEPTION WHEN NO_DATA_FOUND THEN RETURN 0;
END fn_total_reclamado_reporte;
/

SELECT fn_total_reclamado_reporte(1) AS total_reclamado FROM DUAL;