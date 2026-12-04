CREATE TABLE poliza_por_viaje_frag (
    id_poliza NUMBER(10) NOT NULL, id_viaje NUMBER(10) NOT NULL,
    id_aseguradora NUMBER(10) NOT NULL, id_plan NUMBER(10) NOT NULL,
    nro_poliza VARCHAR2(30) NOT NULL, valor_asegurado NUMBER(10,2) NOT NULL,
    prima NUMBER(10,2) NOT NULL, fecha_emision TIMESTAMP NOT NULL,
    estado VARCHAR2(12) NOT NULL,
    CONSTRAINT pk_poliza_frag PRIMARY KEY (id_poliza)
)
PARTITION BY RANGE (fecha_emision) (
    PARTITION polizas_2026_q1 VALUES LESS THAN (TIMESTAMP '2026-04-01 00:00:00'),
    PARTITION polizas_2026_q2 VALUES LESS THAN (TIMESTAMP '2026-07-01 00:00:00'),
    PARTITION polizas_2026_q3 VALUES LESS THAN (TIMESTAMP '2026-10-01 00:00:00'),
    PARTITION polizas_2026_q4 VALUES LESS THAN (MAXVALUE)
);

INSERT INTO poliza_por_viaje_frag
SELECT id_poliza, id_viaje, id_aseguradora, id_plan, nro_poliza,
       valor_asegurado, prima, fecha_emision, estado
FROM poliza_por_viaje;
COMMIT;

-- Consultas de verificación (Particiones y PARTITION RANGE SINGLE):
EXEC DBMS_STATS.GATHER_TABLE_STATS(USER, 'POLIZA_POR_VIAJE_FRAG');

SELECT partition_name, num_rows FROM user_tab_partitions
WHERE table_name = 'POLIZA_POR_VIAJE_FRAG' ORDER BY partition_position;

EXPLAIN PLAN FOR
SELECT * FROM poliza_por_viaje_frag
WHERE fecha_emision >= TIMESTAMP '2026-04-01 00:00:00'
  AND fecha_emision <  TIMESTAMP '2026-07-01 00:00:00';
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);