CREATE ROLE IF NOT EXISTS iot_ingestor WITH PASSWORD = '********' AND SUPERUSER = false AND LOGIN = true;
GRANT MODIFY ON KEYSPACE cargasegura_telemetry TO iot_ingestor;