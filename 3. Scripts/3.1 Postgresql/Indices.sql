-- 1. Sebastián Omonte — Tabla: viaje_mudanza (id_cliente)
CREATE INDEX ix_viaje_cliente ON cargasegura.viaje_mudanza(id_cliente);
EXPLAIN ANALYZE SELECT * FROM cargasegura.viaje_mudanza WHERE id_cliente = 45;

-- 2. Cristian Cajahuanca — Tabla: vehiculo_mudanza (id_transportista)
CREATE INDEX ix_vehiculo_transp ON cargasegura.vehiculo_mudanza(id_transportista);
EXPLAIN ANALYZE SELECT * FROM cargasegura.vehiculo_mudanza WHERE id_transportista = 1;

-- 3. Jefri Tuncar — Tabla: inventario_foto (id_viaje)
CREATE INDEX ix_foto_viaje ON cargasegura.inventario_foto(id_viaje);
EXPLAIN ANALYZE SELECT * FROM cargasegura.inventario_foto WHERE id_viaje = 10;

-- 4. Jhery Morales — Tabla: item_inventario (id_foto)
CREATE INDEX ix_item_foto ON cargasegura.item_inventario(id_foto);
EXPLAIN ANALYZE SELECT * FROM cargasegura.item_inventario WHERE id_foto = 15;

-- 5. José Martínez — Tabla: viaje_mudanza (estado)
CREATE INDEX ix_viaje_estado ON cargasegura.viaje_mudanza(estado);
EXPLAIN ANALYZE SELECT * FROM cargasegura.viaje_mudanza WHERE estado = 'PROGRAMADO';