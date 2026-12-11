-- =====================================================
-- OPERACIÓN MAREA ALTA
-- Gestión de ayudas humanitarias - Buenaventura
-- Compatible con MariaDB 10.4 (XAMPP)
-- =====================================================

DROP DATABASE IF EXISTS marea_alta;
CREATE DATABASE marea_alta
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_general_ci;
USE marea_alta;

-- -----------------------------------------------------
-- Tablas independientes (catálogos)
-- -----------------------------------------------------

CREATE TABLE division_territorial (
  id_division INT AUTO_INCREMENT PRIMARY KEY,
  nombre      VARCHAR(100) NOT NULL,
  tipo        ENUM('barrio','corregimiento','vereda','comunidad') NOT NULL,
  zona        ENUM('urbana','rural') NOT NULL
) ENGINE=InnoDB;

CREATE TABLE tipo_necesidad (
  id_tipo_necesidad INT AUTO_INCREMENT PRIMARY KEY,
  nombre            VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE tipo_ayuda (
  id_tipo_ayuda INT AUTO_INCREMENT PRIMARY KEY,
  nombre        VARCHAR(100) NOT NULL,
  unidad_medida VARCHAR(30)  NOT NULL
) ENGINE=InnoDB;

CREATE TABLE punto_atencion (
  id_punto  INT AUTO_INCREMENT PRIMARY KEY,
  nombre    VARCHAR(100) NOT NULL,
  ubicacion VARCHAR(200) NOT NULL,
  activo    BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

CREATE TABLE usuario (
  id_usuario INT AUTO_INCREMENT PRIMARY KEY,
  nombre     VARCHAR(100) NOT NULL,
  correo     VARCHAR(120) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE funcion (
  id_funcion   INT AUTO_INCREMENT PRIMARY KEY,
  nombre       VARCHAR(100) NOT NULL,
  tipo_permiso ENUM('consultar','registrar','autorizar') NOT NULL
) ENGINE=InnoDB;

CREATE TABLE donante (
  id_donante   INT AUTO_INCREMENT PRIMARY KEY,
  nombre       VARCHAR(120) NOT NULL,
  tipo_donante VARCHAR(50)  NOT NULL,
  contacto     VARCHAR(120)
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- Hogar y reportes
-- -----------------------------------------------------

CREATE TABLE hogar (
  id_hogar               INT AUTO_INCREMENT PRIMARY KEY,
  nombre_contacto        VARCHAR(100) NOT NULL,
  telefono_contacto      VARCHAR(20)  NOT NULL,
  num_personas           INT NOT NULL,
  hay_ninos_pequenos     BOOLEAN NOT NULL DEFAULT FALSE,
  hay_mayores            BOOLEAN NOT NULL DEFAULT FALSE,
  hay_gestantes          BOOLEAN NOT NULL DEFAULT FALSE,
  hay_movilidad_reducida BOOLEAN NOT NULL DEFAULT FALSE,
  referencia_ubicacion   VARCHAR(200) NULL,
  fecha_registro         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  id_division            INT NOT NULL,
  CONSTRAINT chk_hogar_personas CHECK (num_personas > 0),
  CONSTRAINT fk_hogar_division
    FOREIGN KEY (id_division) REFERENCES division_territorial(id_division)
) ENGINE=InnoDB;

CREATE TABLE reporte_necesidad (
  id_reporte        INT AUTO_INCREMENT PRIMARY KEY,
  urgencia          ENUM('baja','media','alta','critica') NOT NULL,
  cantidad_estimada INT NULL,
  observaciones     VARCHAR(255) NULL,
  estado            VARCHAR(30) NOT NULL DEFAULT 'pendiente',
  fecha_reporte     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  id_hogar          INT NOT NULL,
  id_tipo_necesidad INT NOT NULL,
  CONSTRAINT fk_reporte_hogar
    FOREIGN KEY (id_hogar) REFERENCES hogar(id_hogar),
  CONSTRAINT fk_reporte_tipo_necesidad
    FOREIGN KEY (id_tipo_necesidad) REFERENCES tipo_necesidad(id_tipo_necesidad)
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- Entregas
-- -----------------------------------------------------

CREATE TABLE entrega (
  id_entrega     INT AUTO_INCREMENT PRIMARY KEY,
  fecha_entrega  DATETIME NOT NULL,
  fecha_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  estado         VARCHAR(30) NOT NULL DEFAULT 'programada',
  id_hogar       INT NOT NULL,
  id_punto       INT NOT NULL,
  id_usuario     INT NOT NULL,
  CONSTRAINT fk_entrega_hogar
    FOREIGN KEY (id_hogar) REFERENCES hogar(id_hogar),
  CONSTRAINT fk_entrega_punto
    FOREIGN KEY (id_punto) REFERENCES punto_atencion(id_punto),
  CONSTRAINT fk_entrega_usuario
    FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
) ENGINE=InnoDB;

-- Entidad débil: identificada por ENTREGA + TIPO_AYUDA
CREATE TABLE detalle_entrega (
  id_entrega         INT NOT NULL,
  id_tipo_ayuda      INT NOT NULL,
  cantidad_entregada INT NOT NULL,
  PRIMARY KEY (id_entrega, id_tipo_ayuda),
  CONSTRAINT chk_det_entrega_cant CHECK (cantidad_entregada > 0),
  CONSTRAINT fk_detent_entrega
    FOREIGN KEY (id_entrega) REFERENCES entrega(id_entrega),
  CONSTRAINT fk_detent_tipo_ayuda
    FOREIGN KEY (id_tipo_ayuda) REFERENCES tipo_ayuda(id_tipo_ayuda)
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- Donaciones
-- -----------------------------------------------------

CREATE TABLE donacion (
  id_donacion    INT AUTO_INCREMENT PRIMARY KEY,
  fecha_donacion DATETIME NOT NULL,
  fecha_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  id_donante     INT NOT NULL,
  id_usuario     INT NOT NULL,
  CONSTRAINT fk_donacion_donante
    FOREIGN KEY (id_donante) REFERENCES donante(id_donante),
  CONSTRAINT fk_donacion_usuario
    FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
) ENGINE=InnoDB;

-- Entidad débil: identificada por DONACION + TIPO_AYUDA
CREATE TABLE detalle_donacion (
  id_donacion       INT NOT NULL,
  id_tipo_ayuda     INT NOT NULL,
  cantidad_recibida INT NOT NULL,
  PRIMARY KEY (id_donacion, id_tipo_ayuda),
  CONSTRAINT chk_det_don_cant CHECK (cantidad_recibida > 0),
  CONSTRAINT fk_detdon_donacion
    FOREIGN KEY (id_donacion) REFERENCES donacion(id_donacion),
  CONSTRAINT fk_detdon_tipo_ayuda
    FOREIGN KEY (id_tipo_ayuda) REFERENCES tipo_ayuda(id_tipo_ayuda)
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- Funciones de los usuarios
-- -----------------------------------------------------

CREATE TABLE asignacion_funcion (
  id_asignacion INT AUTO_INCREMENT PRIMARY KEY,
  fecha_inicio  DATE NOT NULL,
  fecha_fin     DATE NULL,
  activa        BOOLEAN NOT NULL DEFAULT TRUE,
  id_usuario    INT NOT NULL,
  id_funcion    INT NOT NULL,
  CONSTRAINT fk_asig_usuario
    FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario),
  CONSTRAINT fk_asig_funcion
    FOREIGN KEY (id_funcion) REFERENCES funcion(id_funcion)
) ENGINE=InnoDB;

-- Verificación
SHOW TABLES;
