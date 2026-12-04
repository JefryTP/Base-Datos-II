CREATE PROFILE perfil_cs LIMIT
    FAILED_LOGIN_ATTEMPTS 5
    PASSWORD_LIFE_TIME 90
    PASSWORD_LOCK_TIME 1;

-- 1. Administrador: usr_admin_cs (Jefri Said Tuncar Pari)
CREATE ROLE rol_admin_cs;
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE, CREATE PROCEDURE TO rol_admin_cs;
BEGIN
  FOR t IN (SELECT table_name FROM all_tables WHERE owner = 'CARGASEGURA') LOOP
    EXECUTE IMMEDIATE 'GRANT SELECT, INSERT, UPDATE, DELETE ON cargasegura.' || t.table_name || ' TO rol_admin_cs';
  END LOOP;
END;
/
CREATE USER usr_admin_cs IDENTIFIED BY "********" PROFILE perfil_cs;
GRANT rol_admin_cs TO usr_admin_cs;

-- 2. Ajustador: usr_ajustador_cs (Jhery André Morales Bernal)
CREATE ROLE rol_ajustador_cs;
GRANT CREATE SESSION TO rol_ajustador_cs;
BEGIN
  FOR t IN (SELECT table_name FROM all_tables WHERE owner = 'CARGASEGURA') LOOP
    EXECUTE IMMEDIATE 'GRANT SELECT ON cargasegura.' || t.table_name || ' TO rol_ajustador_cs';
  END LOOP;
END;
/
GRANT INSERT, UPDATE ON cargasegura.reporte_dano TO rol_ajustador_cs;
GRANT INSERT, UPDATE ON cargasegura.dano_detalle TO rol_ajustador_cs;
GRANT INSERT, UPDATE ON cargasegura.liquidacion_siniestro TO rol_ajustador_cs;
CREATE USER usr_ajustador_cs IDENTIFIED BY "********" PROFILE perfil_cs;
GRANT rol_ajustador_cs TO usr_ajustador_cs;

-- 3. Analista solo lectura: usr_analista_cs (Sebastián Johan Omonte Revilla)
CREATE ROLE rol_analista_cs;
GRANT CREATE SESSION TO rol_analista_cs;
BEGIN
  FOR t IN (SELECT table_name FROM all_tables WHERE owner = 'CARGASEGURA') LOOP
    EXECUTE IMMEDIATE 'GRANT SELECT ON cargasegura.' || t.table_name || ' TO rol_analista_cs';
  END LOOP;
END;
/
CREATE USER usr_analista_cs IDENTIFIED BY "********" PROFILE perfil_cs;
GRANT rol_analista_cs TO usr_analista_cs;

-- Prueba de denegación (ORA-01031):
-- CONNECT usr_analista_cs/********@XE;
SELECT COUNT(*) FROM cargasegura.poliza_por_viaje; -- Permitido
INSERT INTO cargasegura.plan_cobertura (nombre, monto_cobertura_max, tasa_prima) VALUES ('Plan Prueba', 1000, 0.02); -- ORA-01031