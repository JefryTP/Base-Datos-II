DROP SCHEMA IF EXISTS cargasegura CASCADE;
CREATE SCHEMA cargasegura;
SET search_path TO cargasegura;

CREATE TABLE usuario_cliente (
  id_cliente     INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  dni_ruc        VARCHAR(11)  NOT NULL UNIQUE,
  nombres        VARCHAR(100) NOT NULL,
  correo         VARCHAR(100) NOT NULL UNIQUE,
  telefono       VARCHAR(15),
  nse            CHAR(1)      NOT NULL CHECK (nse IN ('B','C')),
  fecha_registro DATE         NOT NULL DEFAULT CURRENT_DATE,
  estado         VARCHAR(10)  NOT NULL DEFAULT 'ACTIVO'
                 CHECK (estado IN ('ACTIVO','INACTIVO'))
);

CREATE TABLE transportista_mudanza (
  id_transportista  INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  ruc               CHAR(11)     NOT NULL UNIQUE,
  razon_social      VARCHAR(120) NOT NULL,
  correo            VARCHAR(100) NOT NULL UNIQUE,
  telefono          VARCHAR(15),
  calificacion_prom NUMERIC(3,2) NOT NULL DEFAULT 0
                    CHECK (calificacion_prom BETWEEN 0 AND 5),
  estado            VARCHAR(12)  NOT NULL DEFAULT 'ACTIVO'
                    CHECK (estado IN ('ACTIVO','SUSPENDIDO','INACTIVO'))
);

CREATE TABLE vehiculo_mudanza (
  id_vehiculo      INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_transportista INTEGER      NOT NULL REFERENCES transportista_mudanza(id_transportista),
  placa            VARCHAR(7)   NOT NULL UNIQUE,
  tipo             VARCHAR(20)  NOT NULL
                   CHECK (tipo IN ('CAMIONETA','FURGON','CAMION_CHICO')),
  capacidad_m3     NUMERIC(6,2) NOT NULL CHECK (capacidad_m3 > 0),
  estado           VARCHAR(15)  NOT NULL DEFAULT 'DISPONIBLE'
                   CHECK (estado IN ('DISPONIBLE','EN_SERVICIO','MANTENIMIENTO'))
);

CREATE TABLE aseguradora (
  id_aseguradora INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  ruc            CHAR(11)     NOT NULL UNIQUE,
  razon_social   VARCHAR(120) NOT NULL,
  correo_contacto VARCHAR(100) NOT NULL,
  estado         VARCHAR(10)  NOT NULL DEFAULT 'ACTIVO'
                 CHECK (estado IN ('ACTIVO','INACTIVO'))
);

CREATE TABLE plan_cobertura (
  id_plan             INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  nombre              VARCHAR(50)  NOT NULL UNIQUE,
  monto_cobertura_max NUMERIC(10,2) NOT NULL CHECK (monto_cobertura_max > 0),
  tasa_prima          NUMERIC(5,4) NOT NULL CHECK (tasa_prima > 0),
  descripcion         VARCHAR(200)
);

CREATE TABLE viaje_mudanza (
  id_viaje          INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_cliente        INTEGER      NOT NULL REFERENCES usuario_cliente(id_cliente),
  id_transportista  INTEGER      NOT NULL REFERENCES transportista_mudanza(id_transportista),
  id_vehiculo       INTEGER      NOT NULL REFERENCES vehiculo_mudanza(id_vehiculo),
  origen            VARCHAR(120) NOT NULL,
  destino           VARCHAR(120) NOT NULL,
  fecha_programada  TIMESTAMP    NOT NULL,
  fecha_fin_real    TIMESTAMP,
  estado            VARCHAR(15)  NOT NULL DEFAULT 'PROGRAMADO'
                    CHECK (estado IN ('PROGRAMADO','EN_CURSO','FINALIZADO','CANCELADO')),
  costo_servicio    NUMERIC(10,2) NOT NULL CHECK (costo_servicio >= 0)
);

CREATE TABLE inventario_foto (
  id_foto        INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_viaje       INTEGER      NOT NULL REFERENCES viaje_mudanza(id_viaje),
  url_foto       VARCHAR(250) NOT NULL,
  fecha_captura  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  tomada_por     VARCHAR(20)  NOT NULL DEFAULT 'CLIENTE'
                 CHECK (tomada_por IN ('CLIENTE','TRANSPORTISTA'))
);

CREATE TABLE item_inventario (
  id_item         INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_foto         INTEGER       NOT NULL REFERENCES inventario_foto(id_foto),
  descripcion     VARCHAR(150)  NOT NULL,
  categoria       VARCHAR(20)   NOT NULL
                  CHECK (categoria IN ('MUEBLE','ELECTRODOMESTICO','ELECTRONICO','FRAGIL','OTRO')),
  valor_declarado NUMERIC(10,2) NOT NULL CHECK (valor_declarado >= 0)
);

CREATE TABLE poliza_por_viaje (
  id_poliza       INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_viaje        INTEGER      NOT NULL UNIQUE REFERENCES viaje_mudanza(id_viaje),
  id_aseguradora  INTEGER      NOT NULL REFERENCES aseguradora(id_aseguradora),
  id_plan         INTEGER      NOT NULL REFERENCES plan_cobertura(id_plan),
  nro_poliza      VARCHAR(30)  NOT NULL UNIQUE,
  valor_asegurado NUMERIC(10,2) NOT NULL CHECK (valor_asegurado > 0),
  prima           NUMERIC(10,2) NOT NULL CHECK (prima >= 0),
  fecha_emision   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  estado          VARCHAR(12)  NOT NULL DEFAULT 'VIGENTE'
                  CHECK (estado IN ('VIGENTE','VENCIDA','ANULADA'))
);

CREATE TABLE pago_prima (
  id_pago    INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_poliza  INTEGER       NOT NULL REFERENCES poliza_por_viaje(id_poliza),
  metodo     VARCHAR(20)   NOT NULL
             CHECK (metodo IN ('TARJETA','BILLETERA_DIGITAL','TRANSFERENCIA')),
  monto      NUMERIC(10,2) NOT NULL CHECK (monto > 0),
  fecha_pago TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  estado     VARCHAR(10)   NOT NULL DEFAULT 'PAGADO'
             CHECK (estado IN ('PENDIENTE','PAGADO','ANULADO'))
);

CREATE TABLE reporte_dano (
  id_reporte     INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_viaje       INTEGER      NOT NULL REFERENCES viaje_mudanza(id_viaje),
  id_poliza      INTEGER      NOT NULL REFERENCES poliza_por_viaje(id_poliza),
  tipo_evento    VARCHAR(10)  NOT NULL CHECK (tipo_evento IN ('DANO','ROBO','PERDIDA')),
  descripcion    VARCHAR(250) NOT NULL,
  fecha_reporte  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  estado         VARCHAR(15)  NOT NULL DEFAULT 'EN_EVALUACION'
                 CHECK (estado IN ('EN_EVALUACION','APROBADO','RECHAZADO'))
);

CREATE TABLE dano_detalle (
  id_detalle       INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_reporte       INTEGER       NOT NULL REFERENCES reporte_dano(id_reporte),
  id_item          INTEGER       NOT NULL REFERENCES item_inventario(id_item),
  monto_reclamado  NUMERIC(10,2) NOT NULL CHECK (monto_reclamado >= 0)
);

CREATE TABLE liquidacion_siniestro (
  id_liquidacion  INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_reporte      INTEGER       NOT NULL UNIQUE REFERENCES reporte_dano(id_reporte),
  monto_liquidado NUMERIC(10,2) NOT NULL CHECK (monto_liquidado >= 0),
  fecha_liquidacion TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
  ajustador       VARCHAR(100)  NOT NULL,
  estado          VARCHAR(12)   NOT NULL DEFAULT 'PAGADA'
                  CHECK (estado IN ('PAGADA','RECHAZADA','EN_PROCESO'))
);

CREATE TABLE calificacion_servicio (
  id_calificacion INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_viaje        INTEGER      NOT NULL UNIQUE REFERENCES viaje_mudanza(id_viaje),
  puntaje         SMALLINT     NOT NULL CHECK (puntaje BETWEEN 1 AND 5),
  comentario      VARCHAR(250),
  fecha           DATE         NOT NULL DEFAULT CURRENT_DATE
);