CREATE SCHEMA IF NOT EXISTS cargasegura;

CREATE TABLE cargasegura.usuario_cliente (
    id_cliente INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    dni_ruc VARCHAR(11) NOT NULL UNIQUE,
    nombres VARCHAR(100) NOT NULL,
    correo VARCHAR(100) NOT NULL UNIQUE,
    telefono VARCHAR(15) NULL,
    nse CHAR(1) NOT NULL CHECK (nse IN ('B','C')),
    fecha_registro DATE NOT NULL DEFAULT CURRENT_DATE,
    estado VARCHAR(10) NOT NULL DEFAULT 'ACTIVO'
);

CREATE TABLE cargasegura.transportista_mudanza (
    id_transportista INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ruc CHAR(11) NOT NULL UNIQUE,
    razon_social VARCHAR(120) NOT NULL,
    correo VARCHAR(100) NOT NULL UNIQUE,
    telefono VARCHAR(15) NULL,
    calificacion_prom NUMERIC(3,2) NOT NULL DEFAULT 5.00 CHECK (calificacion_prom BETWEEN 0 AND 5),
    estado VARCHAR(12) NOT NULL DEFAULT 'ACTIVO'
);

CREATE TABLE cargasegura.vehiculo_mudanza (
    id_vehiculo INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_transportista INTEGER NOT NULL REFERENCES cargasegura.transportista_mudanza(id_transportista),
    placa VARCHAR(7) NOT NULL UNIQUE,
    tipo VARCHAR(20) NOT NULL CHECK (tipo IN ('FURGONETA','CAMION_CHICO','CAMION_MEDIANO')),
    capacidad_m3 NUMERIC(6,2) NOT NULL CHECK (capacidad_m3 > 0),
    estado VARCHAR(15) NOT NULL DEFAULT 'DISPONIBLE'
);

CREATE TABLE cargasegura.viaje_mudanza (
    id_viaje INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_cliente INTEGER NOT NULL REFERENCES cargasegura.usuario_cliente(id_cliente),
    id_transportista INTEGER NOT NULL REFERENCES cargasegura.transportista_mudanza(id_transportista),
    id_vehiculo INTEGER NOT NULL REFERENCES cargasegura.vehiculo_mudanza(id_vehiculo),
    origen VARCHAR(120) NOT NULL,
    destino VARCHAR(120) NOT NULL,
    fecha_programada TIMESTAMP NOT NULL,
    fecha_fin_real TIMESTAMP NULL,
    estado VARCHAR(15) NOT NULL DEFAULT 'PROGRAMADO',
    costo_servicio NUMERIC(10,2) NOT NULL CHECK (costo_servicio >= 0)
);

CREATE TABLE cargasegura.calificacion_servicio (
    id_calificacion INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_viaje INTEGER NOT NULL UNIQUE REFERENCES cargasegura.viaje_mudanza(id_viaje),
    puntaje SMALLINT NOT NULL CHECK (puntaje BETWEEN 1 AND 5),
    comentario VARCHAR(250) NULL,
    fecha DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE cargasegura.inventario_foto (
    id_foto INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_viaje INTEGER NOT NULL REFERENCES cargasegura.viaje_mudanza(id_viaje),
    url_foto VARCHAR(250) NOT NULL,
    fecha_captura TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    tomada_por VARCHAR(20) NOT NULL DEFAULT 'CLIENTE'
);

CREATE TABLE cargasegura.item_inventario (
    id_item INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_foto INTEGER NOT NULL REFERENCES cargasegura.inventario_foto(id_foto),
    descripcion VARCHAR(150) NOT NULL,
    categoria VARCHAR(20) NOT NULL CHECK (categoria IN ('ELECTRO','MUEBLE','VIDRIO','ARTE','OTRO')),
    valor_declarado NUMERIC(10,2) NOT NULL CHECK (valor_declarado >= 0)
);