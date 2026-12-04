REVOKE ALL ON DATABASE cargasegura FROM PUBLIC;
GRANT CONNECT ON DATABASE cargasegura TO rol_admin_cs, rol_operador_cs, rol_analista_cs;

-- 1. Administrador: usr_admin_cs (Jefri Said Tuncar Pari)
CREATE ROLE rol_admin_cs NOLOGIN;
GRANT USAGE, CREATE ON SCHEMA cargasegura TO rol_admin_cs;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA cargasegura TO rol_admin_cs;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA cargasegura TO rol_admin_cs;
CREATE USER usr_admin_cs WITH PASSWORD '********';
GRANT rol_admin_cs TO usr_admin_cs;

-- 2. Operador: usr_operador_cs (Cristian Alberto Cajahuanca Alania)
CREATE ROLE rol_operador_cs NOLOGIN;
GRANT USAGE ON SCHEMA cargasegura TO rol_operador_cs;
GRANT SELECT ON ALL TABLES IN SCHEMA cargasegura TO rol_operador_cs;
GRANT INSERT, UPDATE ON cargasegura.viaje_mudanza, cargasegura.inventario_foto, cargasegura.item_inventario TO rol_operador_cs;
GRANT USAGE ON ALL SEQUENCES IN SCHEMA cargasegura TO rol_operador_cs;
CREATE USER usr_operador_cs WITH PASSWORD '********';
GRANT rol_operador_cs TO usr_operador_cs;

-- 3. Analista solo lectura: usr_analista_cs (José Alessandro Martínez Girón)
CREATE ROLE rol_analista_cs NOLOGIN;
GRANT USAGE ON SCHEMA cargasegura TO rol_analista_cs;
GRANT SELECT ON ALL TABLES IN SCHEMA cargasegura TO rol_analista_cs;
CREATE USER usr_analista_cs WITH PASSWORD '********';
GRANT rol_analista_cs TO usr_analista_cs;

-- Prueba de denegación (ejecutar línea por línea):
SET ROLE usr_analista_cs;
SELECT COUNT(*) FROM cargasegura.viaje_mudanza; -- Permitido
INSERT INTO cargasegura.calificacion_servicio (id_viaje, puntaje) VALUES (1, 5); -- ERROR 42501
RESET ROLE;