-- 1. Sebastián Omonte — Tabla: poliza_por_viaje (id_aseguradora)
CREATE INDEX ix_poliza_aseguradora ON poliza_por_viaje(id_aseguradora);
SELECT * FROM poliza_por_viaje WHERE id_aseguradora = 1;

-- 2. Cristian Cajahuanca — Tabla: poliza_por_viaje (id_plan)
CREATE INDEX ix_poliza_plan ON poliza_por_viaje(id_plan);
SELECT * FROM poliza_por_viaje WHERE id_plan = 2;

-- 3. Jefri Tuncar — Tabla: pago_prima (id_poliza)
CREATE INDEX ix_pago_poliza ON pago_prima(id_poliza);
SELECT * FROM pago_prima WHERE id_poliza = 50;

-- 4. Jhery Morales — Tabla: reporte_dano (id_viaje)
CREATE INDEX ix_reporte_viaje ON reporte_dano(id_viaje);
SELECT * FROM reporte_dano WHERE id_viaje = 12;

-- 5. José Martínez — Tabla: dano_detalle (id_reporte)
CREATE INDEX ix_danodet_reporte ON dano_detalle(id_reporte);
SELECT * FROM dano_detalle WHERE id_reporte = 5;