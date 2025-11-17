ALTER SESSION SET NLS_DATE_FORMAT = 'DD/MM/YYYY';

--DROP TABLE comisiones_ticket CASCADE CONSTRAINTS;
--DROP TABLE tickets_concierto CASCADE CONSTRAINTS;
--DROP TABLE est_civil CASCADE CONSTRAINTS;
--DROP TABLE asignacion_familiar CASCADE CONSTRAINTS;
--DROP TABLE detalle_bonificaciones_trabajador CASCADE CONSTRAINTS;
--DROP TABLE trabajador CASCADE CONSTRAINTS;
--DROP TABLE bono_escolar CASCADE CONSTRAINTS;
--DROP TABLE bono_antiguedad CASCADE CONSTRAINTS;
--DROP TABLE isapre CASCADE CONSTRAINTS;
--DROP TABLE afp CASCADE CONSTRAINTS;
--DROP TABLE estado_civil CASCADE CONSTRAINTS;
--DROP TABLE tipo_trabajador CASCADE CONSTRAINTS;
--DROP TABLE comuna_ciudad CASCADE CONSTRAINTS;

--DROP SEQUENCE seq_det_bonif;
--DROP SEQUENCE seq_cat;
--DROP SEQUENCE seq_com;
--DROP SEQUENCE seq_porc_com_annos;


CREATE SEQUENCE seq_cat;
CREATE SEQUENCE seq_com START WITH 80;
CREATE SEQUENCE seq_porc_com_annos;
CREATE SEQUENCE seq_det_bonif START WITH 100 INCREMENT BY 10;



CREATE TABLE afp (
  cod_afp         NUMBER(2) CONSTRAINT pk_afp PRIMARY KEY,
  nombre_afp      VARCHAR2(30) NOT NULL,
  porc_descto_afp NUMBER(2) NOT NULL
);

CREATE TABLE isapre (
  cod_isapre         NUMBER(2) CONSTRAINT pk_isapre PRIMARY KEY,
  nombre_isapre      VARCHAR2(30) NOT NULL,
  porc_descto_isapre NUMBER(2) NOT NULL
);

CREATE TABLE comuna_ciudad (
  id_ciudad     NUMBER(3) NOT NULL,
  nombre_ciudad VARCHAR2(30) NOT NULL,
  CONSTRAINT pk_ciudad PRIMARY KEY ( id_ciudad )
);

CREATE TABLE tipo_trabajador (
  id_categoria   NUMBER(1) NOT NULL,
  desc_categoria VARCHAR2(30) NOT NULL,
  CONSTRAINT pk_tipo_trab PRIMARY KEY ( id_categoria )
);

CREATE TABLE estado_civil (
  id_estcivil   NUMBER(1) NOT NULL,
  desc_estcivil VARCHAR2(25) NOT NULL,
  CONSTRAINT pk_estado_civil_ PRIMARY KEY ( id_estcivil )
);

CREATE TABLE bono_escolar (
  id_escolar NUMBER(2) NOT NULL,
  sigla      VARCHAR2(6) NOT NULL,
  descrip    VARCHAR2(50) NOT NULL,
  porc_bono  NUMBER(2),
  CONSTRAINT pk_escolaridad PRIMARY KEY ( id_escolar )
);

CREATE TABLE trabajador (
  numrut           NUMBER(10) NOT NULL,
  dvrut            VARCHAR2(1) NOT NULL,
  appaterno        VARCHAR2(20) NOT NULL,
  apmaterno        VARCHAR2(20) NOT NULL,
  nombre           VARCHAR2(25) NOT NULL,
  direccion        VARCHAR2(35) NOT NULL,
  fonofijo         VARCHAR2(15) NOT NULL,
  fecnac           DATE,
  fecing           DATE NOT NULL,
  sueldo_base      NUMBER(7) NOT NULL,
  id_ciudad        NUMBER(3),
  id_categoria_t   NUMBER(1),
  id_escolaridad_t NUMBER(2) NOT NULL,
  cod_afp          NUMBER(2) NOT NULL,
  cod_isapre       NUMBER(2) NOT NULL,
  CONSTRAINT pk_trabajador PRIMARY KEY ( numrut ),
  CONSTRAINT fk_trabajador_ciudad FOREIGN KEY ( id_ciudad )
    REFERENCES comuna_ciudad ( id_ciudad ),
  CONSTRAINT fk_trabajador_afp FOREIGN KEY ( cod_afp )
    REFERENCES afp ( cod_afp ),
  CONSTRAINT fk_trabajador_isapre FOREIGN KEY ( cod_isapre )
    REFERENCES isapre ( cod_isapre ),
  CONSTRAINT fk_trabajador_escolaridad FOREIGN KEY ( id_escolaridad_t )
    REFERENCES bono_escolar ( id_escolar ),
  CONSTRAINT fk_trabajador_tipo_t FOREIGN KEY ( id_categoria_t )
    REFERENCES tipo_trabajador ( id_categoria )
);

CREATE TABLE asignacion_familiar (
  numrut_carga    NUMBER(10) NOT NULL CONSTRAINT pk_asg_familiar PRIMARY KEY,
  dvrut_carga     VARCHAR2(1) NOT NULL,
  appaterno_carga VARCHAR2(15) NOT NULL,
  apmaterno_carga VARCHAR2(15) NOT NULL,
  nombre_carga    VARCHAR2(25) NOT NULL,
  numrut_t        NUMBER(10) NOT NULL,
  CONSTRAINT fk_asgn_familiar_t FOREIGN KEY ( numrut_t )
    REFERENCES trabajador ( numrut )
);

CREATE TABLE detalle_bonificaciones_trabajador (
  num                   NUMBER(10) CONSTRAINT pk_det_bont PRIMARY KEY,
  rut                   VARCHAR2(20 BYTE),
  nombre_trabajador     VARCHAR2(70 BYTE),
  sueldo_base           NUMBER(7) NOT NULL,
  num_ticket            VARCHAR2(12) NOT NULL,
  direccion             VARCHAR2(50) NOT NULL,
  sistema_salud         VARCHAR2(30) NOT NULL,
  monto                 NUMBER(8) NOT NULL,
  bonif_x_ticket        NUMBER(8) NOT NULL,
  simulacion_x_ticket   NUMBER(8) NOT NULL,
  simulacion_antiguedad NUMBER(8) NOT NULL
);

CREATE TABLE tickets_concierto (
  nro_ticket   NUMBER(10) PRIMARY KEY,
  fecha_ticket DATE NOT NULL,
  monto_ticket NUMBER(15) NOT NULL,
  id_cliente   NUMBER(10) NOT NULL,
  numrut_t     NUMBER(10) NOT NULL,
  CONSTRAINT fk_ftrabajador FOREIGN KEY ( numrut_t )
    REFERENCES trabajador ( numrut )
);

CREATE TABLE bono_antiguedad (
  id              NUMBER(2) CONSTRAINT pk_annos_trabajados PRIMARY KEY,
  limite_inferior NUMBER(2) NOT NULL,
  limite_superior NUMBER(2) NOT NULL,
  porcentaje      NUMBER(3, 2) NOT NULL
);

CREATE TABLE comisiones_ticket (
  nro_ticket     NUMBER(10) NOT NULL PRIMARY KEY,
  valor_comision NUMBER(10) NOT NULL,
  CONSTRAINT fk_vta_ticket FOREIGN KEY ( nro_ticket )
    REFERENCES tickets_concierto ( nro_ticket )
);

CREATE TABLE est_civil (
  numrut_t        NUMBER(10) NOT NULL,
  id_estcivil_est NUMBER(1) NOT NULL,
  fecini_estcivil DATE NOT NULL,
  fecter_estcivil DATE,
  CONSTRAINT pk_est_civil PRIMARY KEY (numrut_t, id_estcivil_est),
  CONSTRAINT fk_est_civil_trab FOREIGN KEY ( numrut_t )
    REFERENCES trabajador ( numrut ),
  CONSTRAINT fk_civil_estciv FOREIGN KEY ( id_estcivil_est )
    REFERENCES estado_civil ( id_estcivil )
);


SELECT
  t.numrut || '-' || t.dvrut AS "RUT",
  t.nombre || ' ' || t.appaterno || ' ' || t.apmaterno AS "NOMBRE",
  ROUND(t.sueldo_base) AS "SUELDO_BASE",
  cc.nombre_ciudad AS "COMUNA",
  cc.nombre_ciudad AS "CIUDAD",
  NVL(t.fonofijo, 'SIN TELEFONO') AS "TELEFONO"
FROM trabajador t
LEFT JOIN comuna_ciudad cc ON t.id_ciudad = cc.id_ciudad
WHERE t.sueldo_base BETWEEN 650000 AND 3000000
ORDER BY cc.nombre_ciudad DESC, ROUND(t.sueldo_base) ASC;

SELECT
  t.numrut || '-' || t.dvrut AS "RUT",
  t.nombre || ' ' || t.appaterno || ' ' || t.apmaterno AS "NOMBRE",
  COUNT(tc.nro_ticket) AS "CANT_TICKETS_VENDIDOS",
  SUM(tc.monto_ticket) AS "TOTAL_VENDIDO",
  ROUND(SUM(NVL(ct.valor_comision, 0))) AS "COMISION_TOTAL",
  cc.nombre_ciudad AS "COMUNA"
FROM trabajador t
JOIN tipo_trabajador tt ON t.id_categoria_t = tt.id_categoria
LEFT JOIN tickets_concierto tc ON t.numrut = tc.numrut_t
LEFT JOIN comisiones_ticket ct ON tc.nro_ticket = ct.nro_ticket
LEFT JOIN comuna_ciudad cc ON t.id_ciudad = cc.id_ciudad
WHERE UPPER(tt.desc_categoria) = 'CAJERO'
GROUP BY t.numrut, t.dvrut, t.nombre, t.appaterno, t.apmaterno, cc.nombre_ciudad
HAVING SUM(tc.monto_ticket) > 50000
ORDER BY SUM(tc.monto_ticket) DESC;

SELECT
  t.numrut || '-' || t.dvrut AS "RUT",
  t.nombre || ' ' || t.appaterno || ' ' || t.apmaterno AS "NOMBRE",
  ROUND(MONTHS_BETWEEN(SYSDATE, t.fecing) / 12) AS "ANOS_TRABAJADOS",
  ROUND(t.sueldo_base *
        (SELECT ba.porcentaje
         FROM bono_antiguedad ba
         WHERE ROUND(MONTHS_BETWEEN(SYSDATE, t.fecing) / 12)
               BETWEEN ba.limite_inferior AND ba.limite_superior
         AND ROWNUM = 1
        )
  ) AS "BONO_ANTIGUEDAD",
  CASE WHEN UPPER(i.nombre_isapre) = 'FONASA' THEN ROUND(t.sueldo_base * 0.01) ELSE 0 END AS "BONO_FONASA",
  ROUND(
    NVL(
      (t.sueldo_base *
        (SELECT ba.porcentaje
         FROM bono_antiguedad ba
         WHERE ROUND(MONTHS_BETWEEN(SYSDATE, t.fecing) / 12)
               BETWEEN ba.limite_inferior AND ba.limite_superior
         AND ROWNUM = 1
        )
      ), 0
    )
    +
    CASE WHEN UPPER(i.nombre_isapre) = 'FONASA' THEN t.sueldo_base * 0.01 ELSE 0 END
  ) AS "TOTAL_BONO"
FROM trabajador t
LEFT JOIN isapre i ON t.cod_isapre = i.cod_isapre
WHERE EXISTS (
    SELECT 1 FROM est_civil ec
    WHERE ec.numrut_t = t.numrut
      AND (ec.fecter_estcivil IS NULL OR ec.fecter_estcivil > SYSDATE)
)
ORDER BY t.numrut ASC;
