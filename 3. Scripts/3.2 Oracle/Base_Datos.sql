CREATE TABLE usuario_cliente (
  id_cliente     NUMBER GENERATED ALWAYS AS IDENTITY,
  dni_ruc        VARCHAR2(11)  NOT NULL UNIQUE,
  nombres        VARCHAR2(100) NOT NULL,
  correo         VARCHAR2(100) NOT NULL UNIQUE,
  telefono       VARCHAR2(15),
  nse            CHAR(1)       NOT NULL CHECK (nse IN ('B','C')),
  fecha_registro DATE          DEFAULT SYSDATE NOT NULL,
  estado         VARCHAR2(10)  DEFAULT 'ACTIVO' NOT NULL
                 CHECK (estado IN ('ACTIVO','INACTIVO')),
  CONSTRAINT pk_usuario_cliente PRIMARY KEY (id_cliente)
);

CREATE TABLE transportista_mudanza (
  id_transportista  NUMBER GENERATED ALWAYS AS IDENTITY,
  ruc               CHAR(11)      NOT NULL UNIQUE,
  razon_social      VARCHAR2(120) NOT NULL,
  correo            VARCHAR2(100) NOT NULL UNIQUE,
  telefono          VARCHAR2(15),
  calificacion_prom NUMBER(3,2)   DEFAULT 0 NOT NULL
                    CHECK (calificacion_prom BETWEEN 0 AND 5),
  estado            VARCHAR2(12)  DEFAULT 'ACTIVO' NOT NULL
                    CHECK (estado IN ('ACTIVO','SUSPENDIDO','INACTIVO')),
  CONSTRAINT pk_transportista PRIMARY KEY (id_transportista)
);

CREATE TABLE vehiculo_mudanza (
  id_vehiculo      NUMBER GENERATED ALWAYS AS IDENTITY,
  id_transportista NUMBER       NOT NULL REFERENCES transportista_mudanza(id_transportista),
  placa            VARCHAR2(7)  NOT NULL UNIQUE,
  tipo             VARCHAR2(20) NOT NULL
                   CHECK (tipo IN ('CAMIONETA','FURGON','CAMION_CHICO')),
  capacidad_m3     NUMBER(6,2)  NOT NULL CHECK (capacidad_m3 > 0),
  estado           VARCHAR2(15) DEFAULT 'DISPONIBLE' NOT NULL
                   CHECK (estado IN ('DISPONIBLE','EN_SERVICIO','MANTENIMIENTO')),
  CONSTRAINT pk_vehiculo PRIMARY KEY (id_vehiculo)
);

CREATE TABLE aseguradora (
  id_aseguradora  NUMBER GENERATED ALWAYS AS IDENTITY,
  ruc             CHAR(11)      NOT NULL UNIQUE,
  razon_social    VARCHAR2(120) NOT NULL,
  correo_contacto VARCHAR2(100) NOT NULL,
  estado          VARCHAR2(10)  DEFAULT 'ACTIVO' NOT NULL
                  CHECK (estado IN ('ACTIVO','INACTIVO')),
  CONSTRAINT pk_aseguradora PRIMARY KEY (id_aseguradora)
);

CREATE TABLE plan_cobertura (
  id_plan             NUMBER GENERATED ALWAYS AS IDENTITY,
  nombre              VARCHAR2(50)  NOT NULL UNIQUE,
  monto_cobertura_max NUMBER(10,2)  NOT NULL CHECK (monto_cobertura_max > 0),
  tasa_prima          NUMBER(5,4)   NOT NULL CHECK (tasa_prima > 0),
  descripcion         VARCHAR2(200),
  CONSTRAINT pk_plan_cobertura PRIMARY KEY (id_plan)
);

CREATE TABLE viaje_mudanza (
  id_viaje          NUMBER GENERATED ALWAYS AS IDENTITY,
  id_cliente        NUMBER        NOT NULL REFERENCES usuario_cliente(id_cliente),
  id_transportista  NUMBER        NOT NULL REFERENCES transportista_mudanza(id_transportista),
  id_vehiculo       NUMBER        NOT NULL REFERENCES vehiculo_mudanza(id_vehiculo),
  origen            VARCHAR2(120) NOT NULL,
  destino           VARCHAR2(120) NOT NULL,
  fecha_programada  TIMESTAMP     NOT NULL,
  fecha_fin_real    TIMESTAMP,
  estado            VARCHAR2(15)  DEFAULT 'PROGRAMADO' NOT NULL
                    CHECK (estado IN ('PROGRAMADO','EN_CURSO','FINALIZADO','CANCELADO')),
  costo_servicio    NUMBER(10,2)  NOT NULL CHECK (costo_servicio >= 0),
  CONSTRAINT pk_viaje_mudanza PRIMARY KEY (id_viaje)
);

CREATE TABLE inventario_foto (
  id_foto        NUMBER GENERATED ALWAYS AS IDENTITY,
  id_viaje       NUMBER        NOT NULL REFERENCES viaje_mudanza(id_viaje),
  url_foto       VARCHAR2(250) NOT NULL,
  fecha_captura  TIMESTAMP     DEFAULT SYSTIMESTAMP NOT NULL,
  tomada_por     VARCHAR2(20)  DEFAULT 'CLIENTE' NOT NULL
                 CHECK (tomada_por IN ('CLIENTE','TRANSPORTISTA')),
  CONSTRAINT pk_inventario_foto PRIMARY KEY (id_foto)
);

CREATE TABLE item_inventario (
  id_item         NUMBER GENERATED ALWAYS AS IDENTITY,
  id_foto         NUMBER        NOT NULL REFERENCES inventario_foto(id_foto),
  descripcion     VARCHAR2(150) NOT NULL,
  categoria       VARCHAR2(20)  NOT NULL
                  CHECK (categoria IN ('MUEBLE','ELECTRODOMESTICO','ELECTRONICO','FRAGIL','OTRO')),
  valor_declarado NUMBER(10,2)  NOT NULL CHECK (valor_declarado >= 0),
  CONSTRAINT pk_item_inventario PRIMARY KEY (id_item)
);

CREATE TABLE poliza_por_viaje (
  id_poliza       NUMBER GENERATED ALWAYS AS IDENTITY,
  id_viaje        NUMBER        NOT NULL UNIQUE REFERENCES viaje_mudanza(id_viaje),
  id_aseguradora  NUMBER        NOT NULL REFERENCES aseguradora(id_aseguradora),
  id_plan         NUMBER        NOT NULL REFERENCES plan_cobertura(id_plan),
  nro_poliza      VARCHAR2(30)  NOT NULL UNIQUE,
  valor_asegurado NUMBER(10,2)  NOT NULL CHECK (valor_asegurado > 0),
  prima           NUMBER(10,2)  NOT NULL CHECK (prima >= 0),
  fecha_emision   TIMESTAMP     DEFAULT SYSTIMESTAMP NOT NULL,
  estado          VARCHAR2(12)  DEFAULT 'VIGENTE' NOT NULL
                  CHECK (estado IN ('VIGENTE','VENCIDA','ANULADA')),
  CONSTRAINT pk_poliza_por_viaje PRIMARY KEY (id_poliza)
);

CREATE TABLE pago_prima (
  id_pago    NUMBER GENERATED ALWAYS AS IDENTITY,
  id_poliza  NUMBER       NOT NULL REFERENCES poliza_por_viaje(id_poliza),
  metodo     VARCHAR2(20) NOT NULL
             CHECK (metodo IN ('TARJETA','BILLETERA_DIGITAL','TRANSFERENCIA')),
  monto      NUMBER(10,2) NOT NULL CHECK (monto > 0),
  fecha_pago TIMESTAMP    DEFAULT SYSTIMESTAMP NOT NULL,
  estado     VARCHAR2(10) DEFAULT 'PAGADO' NOT NULL
             CHECK (estado IN ('PENDIENTE','PAGADO','ANULADO')),
  CONSTRAINT pk_pago_prima PRIMARY KEY (id_pago)
);

CREATE TABLE reporte_dano (
  id_reporte     NUMBER GENERATED ALWAYS AS IDENTITY,
  id_viaje       NUMBER        NOT NULL REFERENCES viaje_mudanza(id_viaje),
  id_poliza      NUMBER        NOT NULL REFERENCES poliza_por_viaje(id_poliza),
  tipo_evento    VARCHAR2(10)  NOT NULL CHECK (tipo_evento IN ('DANO','ROBO','PERDIDA')),
  descripcion    VARCHAR2(250) NOT NULL,
  fecha_reporte  TIMESTAMP     DEFAULT SYSTIMESTAMP NOT NULL,
  estado         VARCHAR2(15)  DEFAULT 'EN_EVALUACION' NOT NULL
                 CHECK (estado IN ('EN_EVALUACION','APROBADO','RECHAZADO')),
  CONSTRAINT pk_reporte_dano PRIMARY KEY (id_reporte)
);

CREATE TABLE dano_detalle (
  id_detalle       NUMBER GENERATED ALWAYS AS IDENTITY,
  id_reporte       NUMBER       NOT NULL REFERENCES reporte_dano(id_reporte),
  id_item          NUMBER       NOT NULL REFERENCES item_inventario(id_item),
  monto_reclamado  NUMBER(10,2) NOT NULL CHECK (monto_reclamado >= 0),
  CONSTRAINT pk_dano_detalle PRIMARY KEY (id_detalle)
);

CREATE TABLE liquidacion_siniestro (
  id_liquidacion    NUMBER GENERATED ALWAYS AS IDENTITY,
  id_reporte        NUMBER        NOT NULL UNIQUE REFERENCES reporte_dano(id_reporte),
  monto_liquidado   NUMBER(10,2)  NOT NULL CHECK (monto_liquidado >= 0),
  fecha_liquidacion TIMESTAMP     DEFAULT SYSTIMESTAMP NOT NULL,
  ajustador         VARCHAR2(100) NOT NULL,
  estado            VARCHAR2(12)  DEFAULT 'PAGADA' NOT NULL
                    CHECK (estado IN ('PAGADA','RECHAZADA','EN_PROCESO')),
  CONSTRAINT pk_liquidacion_siniestro PRIMARY KEY (id_liquidacion)
);

CREATE TABLE calificacion_servicio (
  id_calificacion NUMBER GENERATED ALWAYS AS IDENTITY,
  id_viaje        NUMBER       NOT NULL UNIQUE REFERENCES viaje_mudanza(id_viaje),
  puntaje         NUMBER(2)    NOT NULL CHECK (puntaje BETWEEN 1 AND 5),
  comentario      VARCHAR2(250),
  fecha           DATE         DEFAULT TRUNC(SYSDATE) NOT NULL,
  CONSTRAINT pk_calificacion_servicio PRIMARY KEY (id_calificacion)
);

BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE calificacion_servicio CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL;
END;
/
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE liquidacion_siniestro CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL;
END;
/
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE dano_detalle CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL;
END;
/
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE reporte_dano CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL;
END;
/
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE pago_prima CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL;
END;
/
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE poliza_por_viaje CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL;
END;
/
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE item_inventario CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL;
END;
/
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE inventario_foto CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL;
END;
/
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE viaje_mudanza CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL;
END;
/
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE plan_cobertura CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL;
END;
/
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE aseguradora CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL;
END;
/
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE vehiculo_mudanza CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL;
END;
/
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE transportista_mudanza CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL;
END;
/
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE usuario_cliente CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL;
END;
/

CREATE INDEX ix_vehiculo_transp   ON vehiculo_mudanza(id_transportista);
CREATE INDEX ix_viaje_cliente     ON viaje_mudanza(id_cliente);
CREATE INDEX ix_viaje_transp      ON viaje_mudanza(id_transportista);
CREATE INDEX ix_foto_viaje        ON inventario_foto(id_viaje);
CREATE INDEX ix_item_foto         ON item_inventario(id_foto);
CREATE INDEX ix_pago_poliza       ON pago_prima(id_poliza);
CREATE INDEX ix_reporte_viaje     ON reporte_dano(id_viaje);
CREATE INDEX ix_reporte_poliza    ON reporte_dano(id_poliza);
CREATE INDEX ix_danodet_reporte   ON dano_detalle(id_reporte);

CREATE OR REPLACE FUNCTION fn_calcular_prima(
    p_valor_asegurado IN NUMBER,
    p_id_plan IN NUMBER
) RETURN NUMBER IS
    v_tasa NUMBER;
    v_prima NUMBER;
BEGIN
    SELECT tasa_prima INTO v_tasa
    FROM plan_cobertura
    WHERE id_plan = p_id_plan;
    
    v_prima := p_valor_asegurado * v_tasa;
    RETURN ROUND(v_prima, 2);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 0;
END fn_calcular_prima;
/

CREATE OR REPLACE PROCEDURE sp_registrar_viaje(
    p_id_cliente IN NUMBER,
    p_id_transportista IN NUMBER,
    p_id_vehiculo IN NUMBER,
    p_origen IN VARCHAR2,
    p_destino IN VARCHAR2,
    p_fecha IN TIMESTAMP,
    p_costo IN NUMBER
) IS
BEGIN
    INSERT INTO viaje_mudanza (
        id_cliente, id_transportista, id_vehiculo, origen, destino, fecha_programada, estado, costo_servicio
    ) VALUES (
        p_id_cliente, p_id_transportista, p_id_vehiculo, p_origen, p_destino, p_fecha, 'PROGRAMADO', p_costo
    );
    COMMIT;
END sp_registrar_viaje;
/
CREATE OR REPLACE PROCEDURE sp_actualizar_estado_reporte(
    p_id_reporte IN NUMBER,
    p_nuevo_estado IN VARCHAR2
) IS
BEGIN
    UPDATE reporte_dano
    SET estado = p_nuevo_estado
    WHERE id_reporte = p_id_reporte;
    COMMIT;
END sp_actualizar_estado_reporte;
/
CREATE OR REPLACE FUNCTION fn_total_pagos_poliza(
    p_id_poliza IN NUMBER
) RETURN NUMBER IS
    v_total NUMBER;
BEGIN
    SELECT NVL(SUM(monto), 0) INTO v_total
    FROM pago_prima
    WHERE id_poliza = p_id_poliza AND estado = 'PAGADO';
    
    RETURN v_total;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 0;
END fn_total_pagos_poliza;
/
CREATE OR REPLACE PROCEDURE sp_registrar_calificacion(
    p_id_viaje IN NUMBER,
    p_puntaje IN NUMBER,
    p_comentario IN VARCHAR2
) IS
BEGIN
    INSERT INTO calificacion_servicio (id_viaje, puntaje, comentario, fecha)
    VALUES (p_id_viaje, p_puntaje, p_comentario, SYSDATE);
    
    UPDATE viaje_mudanza
    SET estado = 'FINALIZADO'
    WHERE id_viaje = p_id_viaje;
    
    COMMIT;
END sp_registrar_calificacion;
/
DECLARE
    v_id_cliente NUMBER;
    v_id_transp NUMBER;
    v_id_vehiculo NUMBER;
    v_id_aseg NUMBER;
    v_id_plan NUMBER;
    v_id_viaje NUMBER;
    v_id_poliza NUMBER;
    v_count NUMBER;
BEGIN
    -- 1. Aseguramos registros base en catálogos si están vacíos
    SELECT COUNT(*) INTO v_count FROM transportista_mudanza;
    IF v_count = 0 THEN
        INSERT INTO transportista_mudanza (ruc, razon_social, correo, telefono, calificacion_prom, estado)
        VALUES ('20601112221', 'Mudanzas Express Lima SAC', 'contacto@expresslima.pe', '999111222', 4.8, 'ACTIVO');
    END IF;
    SELECT id_transportista INTO v_id_transp FROM transportista_mudanza WHERE ROWNUM = 1;

    SELECT COUNT(*) INTO v_count FROM vehiculo_mudanza;
    IF v_count = 0 THEN
        INSERT INTO vehiculo_mudanza (id_transportista, placa, tipo, capacidad_m3, estado)
        VALUES (v_id_transp, 'ABC-123', 'FURGON', 15.50, 'DISPONIBLE');
    END IF;
    SELECT id_vehiculo INTO v_id_vehiculo FROM vehiculo_mudanza WHERE ROWNUM = 1;

    SELECT COUNT(*) INTO v_count FROM aseguradora;
    IF v_count = 0 THEN
        INSERT INTO aseguradora (ruc, razon_social, correo_contacto, estado)
        VALUES ('20100047218', 'Pacífico Seguros Carga', 'siniestros@pacifico.com.pe', 'ACTIVO');
    END IF;
    SELECT id_aseguradora INTO v_id_aseg FROM aseguradora WHERE ROWNUM = 1;

    SELECT COUNT(*) INTO v_count FROM plan_cobertura;
    IF v_count = 0 THEN
        INSERT INTO plan_cobertura (nombre, monto_cobertura_max, tasa_prima, descripcion)
        VALUES ('Plan Urbano Básico', 10000.00, 0.0250, 'Cobertura estándar contra robo y choque');
    END IF;
    SELECT id_plan INTO v_id_plan FROM plan_cobertura WHERE ROWNUM = 1;

    -- 2. Bucle de 500 registros (100 por cada uno de los 5 participantes)
    FOR i IN 1..500 LOOP
        -- Participante 1 (Sebastian): Clientes
        INSERT INTO usuario_cliente (dni_ruc, nombres, correo, telefono, nse, estado)
        VALUES (
            LPAD(TO_CHAR(70000000 + i), 8, '0'),
            'Cliente Prueba ' || i,
            'cliente' || i || '@correo.com',
            '987' || LPAD(TO_CHAR(i), 6, '0'),
            CASE WHEN MOD(i, 2) = 0 THEN 'B' ELSE 'C' END,
            'ACTIVO'
        ) RETURNING id_cliente INTO v_id_cliente;

        -- Participante 2 (Cristian): Viajes de Mudanza
        INSERT INTO viaje_mudanza (id_cliente, id_transportista, id_vehiculo, origen, destino, fecha_programada, estado, costo_servicio)
        VALUES (
            v_id_cliente,
            v_id_transp,
            v_id_vehiculo,
            'Distrito Origen ' || (MOD(i, 15) + 1),
            'Distrito Destino ' || (MOD(i, 20) + 1),
            SYSTIMESTAMP - NUMTODSINTERVAL(i, 'HOUR'),
            'FINALIZADO',
            120.00 + MOD(i, 80)
        ) RETURNING id_viaje INTO v_id_viaje;

        -- Participante 3 (Jefri): Fotos de Inventario
        INSERT INTO inventario_foto (id_viaje, url_foto, tomada_por)
        VALUES (
            v_id_viaje,
            'https://storage.cargasegura.pe/evidencias/viaje_' || v_id_viaje || '.jpg',
            CASE WHEN MOD(i, 3) = 0 THEN 'TRANSPORTISTA' ELSE 'CLIENTE' END
        );

        -- Participante 4 (Jhery): Pólizas Emitidas
        INSERT INTO poliza_por_viaje (id_viaje, id_aseguradora, id_plan, nro_poliza, valor_asegurado, prima, estado)
        VALUES (
            v_id_viaje,
            v_id_aseg,
            v_id_plan,
            'POL-2026-' || LPAD(TO_CHAR(i), 6, '0'),
            3500.00 + (i * 10),
            ROUND((3500.00 + (i * 10)) * 0.025, 2),
            'VIGENTE'
        ) RETURNING id_poliza INTO v_id_poliza;

        -- Participante 5 (José): Pagos de Primas
        INSERT INTO pago_prima (id_poliza, metodo, monto, estado)
        VALUES (
            v_id_poliza,
            CASE WHEN MOD(i, 3) = 0 THEN 'TARJETA' WHEN MOD(i, 3) = 1 THEN 'BILLETERA_DIGITAL' ELSE 'TRANSFERENCIA' END,
            ROUND((3500.00 + (i * 10)) * 0.025, 2),
            'PAGADO'
        );
    END LOOP;

    COMMIT;
END;
/
SELECT 'usuario_cliente' AS tabla, COUNT(*) AS total FROM usuario_cliente
UNION ALL
SELECT 'viaje_mudanza', COUNT(*) FROM viaje_mudanza
UNION ALL
SELECT 'inventario_foto', COUNT(*) FROM inventario_foto
UNION ALL
SELECT 'poliza_por_viaje', COUNT(*) FROM poliza_por_viaje
UNION ALL
SELECT 'pago_prima', COUNT(*) FROM pago_prima;

CREATE INDEX ix_vehiculo_transp   ON vehiculo_mudanza(id_transportista);
CREATE INDEX ix_viaje_cliente     ON viaje_mudanza(id_cliente);
CREATE INDEX ix_viaje_transp      ON viaje_mudanza(id_transportista);
CREATE INDEX ix_foto_viaje        ON inventario_foto(id_viaje);
CREATE INDEX ix_item_foto         ON item_inventario(id_foto);
CREATE INDEX ix_pago_poliza       ON pago_prima(id_poliza);
CREATE INDEX ix_reporte_viaje     ON reporte_dano(id_viaje);
CREATE INDEX ix_reporte_poliza    ON reporte_dano(id_poliza);
CREATE INDEX ix_danodet_reporte   ON dano_detalle(id_reporte);

SELECT * FROM dano_detalle WHERE id_reporte = 5;

SELECT /*+ INDEX(vehiculo_mudanza ix_vehiculo_transp) */ * FROM vehiculo_mudanza WHERE id_transportista = 1;



