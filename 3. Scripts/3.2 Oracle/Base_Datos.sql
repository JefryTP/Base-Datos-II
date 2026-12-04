CREATE TABLE aseguradora (
    id_aseguradora NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ruc CHAR(11) NOT NULL UNIQUE,
    razon_social VARCHAR2(120) NOT NULL,
    correo_contacto VARCHAR2(100) NOT NULL,
    estado VARCHAR2(10) DEFAULT 'ACTIVO' NOT NULL
);

CREATE TABLE plan_cobertura (
    id_plan NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre VARCHAR2(50) NOT NULL UNIQUE,
    monto_cobertura_max NUMBER(10,2) NOT NULL CHECK (monto_cobertura_max > 0),
    tasa_prima NUMBER(5,4) NOT NULL CHECK (tasa_prima > 0),
    descripcion VARCHAR2(200) NULL
);

CREATE TABLE poliza_por_viaje (
    id_poliza NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_viaje NUMBER NOT NULL UNIQUE,
    id_aseguradora NUMBER NOT NULL REFERENCES aseguradora(id_aseguradora),
    id_plan NUMBER NOT NULL REFERENCES plan_cobertura(id_plan),
    nro_poliza VARCHAR2(30) NOT NULL UNIQUE,
    valor_asegurado NUMBER(10,2) NOT NULL CHECK (valor_asegurado > 0),
    prima NUMBER(10,2) NOT NULL CHECK (prima >= 0),
    fecha_emision TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    estado VARCHAR2(12) DEFAULT 'VIGENTE' NOT NULL
);

CREATE TABLE pago_prima (
    id_pago NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_poliza NUMBER NOT NULL REFERENCES poliza_por_viaje(id_poliza),
    metodo VARCHAR2(20) NOT NULL CHECK (metodo IN ('TARJETA','YAPE_PLIN','TRANSFERENCIA')),
    monto NUMBER(10,2) NOT NULL CHECK (monto > 0),
    fecha_pago TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    estado VARCHAR2(10) DEFAULT 'PAGADO' NOT NULL
);

CREATE TABLE reporte_dano (
    id_reporte NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_viaje NUMBER NOT NULL,
    id_poliza NUMBER NOT NULL REFERENCES poliza_por_viaje(id_poliza),
    tipo_evento VARCHAR2(10) NOT NULL CHECK (tipo_evento IN ('DANO','ROBO','PERDIDA')),
    descripcion VARCHAR2(250) NOT NULL,
    fecha_reporte TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    estado VARCHAR2(15) DEFAULT 'EN_EVAL' NOT NULL
);

CREATE TABLE dano_detalle (
    id_detalle NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_reporte NUMBER NOT NULL REFERENCES reporte_dano(id_reporte),
    id_item NUMBER NOT NULL,
    monto_reclamado NUMBER(10,2) NOT NULL CHECK (monto_reclamado >= 0)
);

CREATE TABLE liquidacion_siniestro (
    id_liquidacion NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_reporte NUMBER NOT NULL UNIQUE REFERENCES reporte_dano(id_reporte),
    monto_liquidado NUMBER(10,2) NOT NULL CHECK (monto_liquidado >= 0),
    fecha_liquidacion TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    ajustador VARCHAR2(100) NOT NULL,
    estado VARCHAR2(12) DEFAULT 'PAGADA' NOT NULL
);