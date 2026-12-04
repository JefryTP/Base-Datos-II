CREATE TABLE cargasegura.viaje_mudanza_frag (
    id_viaje INTEGER NOT NULL, id_cliente INTEGER NOT NULL,
    id_transportista INTEGER NOT NULL, id_vehiculo INTEGER NOT NULL,
    origen VARCHAR(120) NOT NULL, destino VARCHAR(120) NOT NULL,
    fecha_programada TIMESTAMP NOT NULL, fecha_fin_real TIMESTAMP NULL,
    estado VARCHAR(15) NOT NULL, costo_servicio NUMERIC(10,2) NOT NULL,
    zona_origen VARCHAR(20) NOT NULL,
    PRIMARY KEY (id_viaje, zona_origen)
) PARTITION BY LIST (zona_origen);

CREATE TABLE cargasegura.viajes_lima_centro PARTITION OF cargasegura.viaje_mudanza_frag FOR VALUES IN ('LIMA_CENTRO');
CREATE TABLE cargasegura.viajes_lima_este   PARTITION OF cargasegura.viaje_mudanza_frag FOR VALUES IN ('LIMA_ESTE');
CREATE TABLE cargasegura.viajes_lima_norte  PARTITION OF cargasegura.viaje_mudanza_frag FOR VALUES IN ('LIMA_NORTE');
CREATE TABLE cargasegura.viajes_lima_sur    PARTITION OF cargasegura.viaje_mudanza_frag FOR VALUES IN ('LIMA_SUR');
CREATE TABLE cargasegura.viajes_otras_zonas PARTITION OF cargasegura.viaje_mudanza_frag DEFAULT;

INSERT INTO cargasegura.viaje_mudanza_frag
SELECT id_viaje, id_cliente, id_transportista, id_vehiculo, origen, destino,
       fecha_programada, fecha_fin_real, estado, costo_servicio,
       CASE
           WHEN origen ILIKE ANY (ARRAY['%Ate%','%Santa Anita%','%La Molina%','%Lurigancho%']) THEN 'LIMA_ESTE'
           WHEN origen ILIKE ANY (ARRAY['%Los Olivos%','%Independencia%','%San Martín de Porres%','%Comas%']) THEN 'LIMA_NORTE'
           WHEN origen ILIKE ANY (ARRAY['%Chorrillos%','%Villa El Salvador%','%San Juan de Miraflores%']) THEN 'LIMA_SUR'
           WHEN origen ILIKE ANY (ARRAY['%Miraflores%','%San Isidro%','%Surco%','%San Borja%','%Lince%']) THEN 'LIMA_CENTRO'
           ELSE 'OTRAS_ZONAS'
       END
FROM cargasegura.viaje_mudanza;

-- Consultas de verificación (Distribución y Partition Pruning):
SELECT tableoid::regclass AS fragmento, COUNT(*) AS registros
FROM cargasegura.viaje_mudanza_frag GROUP BY tableoid ORDER BY 1;

EXPLAIN ANALYZE SELECT * FROM cargasegura.viaje_mudanza_frag WHERE zona_origen = 'LIMA_ESTE';