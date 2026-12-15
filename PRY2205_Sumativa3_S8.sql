/*=============================================================================
  PRY2205 - ACTIVIDAD SUMATIVA 3 - SEMANA 8
  Aplicando control de acceso a bases de datos - Modelo DBMS COLLEGE

  Descripción:
  Implementación de una estrategia de seguridad mediante usuarios, roles,
  privilegios y sinónimos; generación del informe mensual de préstamos y multas;
  y construcción y optimización de una vista de resumen mensual.

  Organización del script:
  Cada sección identifica la cuenta de base de datos que debe ejecutar las
  sentencias. La ejecución se realiza por bloques, utilizando la conexión
  correspondiente al usuario indicado en cada encabezado.

  Dependencias:
  El esquema DBMS COLLEGE debe encontrarse creado y poblado mediante el script
  oficial PRY2205_Exp3_S8_CreaEsquemaPoblado (Forma B), ejecutado por el
  propietario PRY2205_USER1 después de crear la cuenta.
=============================================================================*/

/*=============================================================================
  BLOQUE 1 - USUARIO ADMINISTRADOR: SYS / SYSTEM (Oracle XE) o ADMIN
  CASO 1: CREACIÓN DE CUENTAS Y ASIGNACIÓN DE PRIVILEGIOS DE SISTEMA.

  Se crean las dos cuentas requeridas por el modelo de seguridad. USER1 será
  propietario de los objetos del esquema y responsable de la vista e índices.
  USER2 será la cuenta de procesamiento para generar el informe mensual.
  Se asignan únicamente los privilegios de sistema necesarios para las tareas
  definidas en las instrucciones de la actividad.
=============================================================================*/
-- Las siguientes sentencias permiten eliminar las cuentas y sus objetos en
-- un escenario de reinstalación controlada. Se mantienen deshabilitadas para
-- evitar la eliminación accidental de información existente.
-- DROP USER PRY2205_USER2 CASCADE;
-- DROP USER PRY2205_USER1 CASCADE;

CREATE USER PRY2205_USER1 IDENTIFIED BY "DbmsCollege_2026"
  DEFAULT TABLESPACE USERS
  TEMPORARY TABLESPACE TEMP
  QUOTA 100M ON USERS;

CREATE USER PRY2205_USER2 IDENTIFIED BY "Biblioteca_2026"
  DEFAULT TABLESPACE USERS
  TEMPORARY TABLESPACE TEMP
  QUOTA 30M ON USERS;

GRANT CREATE SESSION TO PRY2205_USER1;
GRANT CREATE SESSION TO PRY2205_USER2;

-- Privilegios de creación requeridos por el propietario del esquema:
-- tablas, vistas, sinónimos privados y sinónimos públicos.
GRANT CREATE TABLE, CREATE VIEW, CREATE SYNONYM,
      CREATE PUBLIC SYNONYM TO PRY2205_USER1;

-- Privilegios requeridos por la cuenta de procesamiento para administrar
-- secuencias, procedimientos almacenados y roles de acceso.
GRANT CREATE SEQUENCE, CREATE PROCEDURE, CREATE ROLE TO PRY2205_USER2;

/*=============================================================================
  BLOQUE 2 - USUARIO PRY2205_USER1
  CREACIÓN Y POBLAMIENTO DEL ESQUEMA DBMS COLLEGE.

  El script de anexo crea las tablas, restricciones de integridad y registros
  de prueba que constituyen la fuente de datos para los casos 2 y 3. La ejecución
  se realiza con USER1 para que esta cuenta sea propietaria de los objetos.
=============================================================================*/
-- Ejecución del archivo oficial del modelo (ajustar la ruta local):
-- @"PRY2205_Exp3_S8_CreaEsquemaPoblado (forma B) 1.sql"

/*=============================================================================
  BLOQUE 3 - USUARIO PRY2205_USER2
  CASO 1: CREACIÓN Y ASIGNACIÓN DE ROLES.

  PRY2205_ROL_D agrupa los privilegios de desarrollo requeridos por USER1.
  PRY2205_ROL_P agrupa los privilegios de procesamiento requeridos por USER2.
  Los privilegios de objeto sobre las tablas propiedad de USER1 se conceden
  posteriormente por el propietario de dichos objetos.
=============================================================================*/
CREATE ROLE PRY2205_ROL_D;
CREATE ROLE PRY2205_ROL_P;

-- Rol de desarrollo: privilegios para administrar objetos del esquema y
-- construir la vista e índices definidos en el Caso 3.
GRANT CREATE TABLE, CREATE VIEW, CREATE SYNONYM,
      CREATE PUBLIC SYNONYM TO PRY2205_ROL_D;

-- Rol de procesamiento: privilegios para crear la secuencia y los
-- procedimientos asociados al proceso de generación del informe mensual.
GRANT CREATE SEQUENCE, CREATE PROCEDURE TO PRY2205_ROL_P;

GRANT PRY2205_ROL_D TO PRY2205_USER1;
GRANT PRY2205_ROL_P TO PRY2205_USER2;

/*=============================================================================
  BLOQUE 4 - USUARIO PRY2205_USER1
  CASO 1: PRIVILEGIOS DE OBJETO Y CREACIÓN DE SINÓNIMOS.

  El propietario concede a PRY2205_ROL_P acceso de lectura sobre las tablas
  requeridas para calcular el informe, además de inserción y consulta sobre la
  tabla de destino. Los sinónimos públicos permiten que USER2 referencie los
  objetos sin utilizar sus nombres calificados reales. Los sinónimos privados
  facilitan el acceso de USER1 a los objetos del esquema durante el Caso 3.
=============================================================================*/
-- Privilegios mínimos de objeto para consultar las fuentes del informe y
-- almacenar y verificar los registros generados en la tabla de destino.
GRANT SELECT ON ALUMNO TO PRY2205_ROL_P;
GRANT SELECT ON CARRERA TO PRY2205_ROL_P;
GRANT SELECT ON LIBRO TO PRY2205_ROL_P;
GRANT SELECT ON PRESTAMO TO PRY2205_ROL_P;
GRANT SELECT ON VALOR_MULTA_PRESTAMO TO PRY2205_ROL_P;
GRANT SELECT ON REBAJA_MULTA TO PRY2205_ROL_P;
GRANT INSERT, SELECT ON DETALLE_PRESTAMO_MENSUAL TO PRY2205_ROL_P;

-- Sinónimos privados del propietario para referenciar las tablas del modelo
-- mediante nombres alternativos durante la construcción de la vista.
CREATE OR REPLACE SYNONYM S_ALUMNO FOR ALUMNO;
CREATE OR REPLACE SYNONYM S_CARRERA FOR CARRERA;
CREATE OR REPLACE SYNONYM S_LIBRO FOR LIBRO;
CREATE OR REPLACE SYNONYM S_PRESTAMO FOR PRESTAMO;
CREATE OR REPLACE SYNONYM S_VALOR_MULTA FOR VALOR_MULTA_PRESTAMO;
CREATE OR REPLACE SYNONYM S_REBAJA_MULTA FOR REBAJA_MULTA;
CREATE OR REPLACE SYNONYM S_DETALLE_PRESTAMO FOR DETALLE_PRESTAMO_MENSUAL;
CREATE OR REPLACE SYNONYM S_RESUMEN_PRESTAMO FOR RESUMEN_PRESTAMO_MENSUAL;

-- Sinónimos públicos que resuelven hacia los objetos de USER1. La existencia
-- del sinónimo no concede permisos: el acceso queda limitado por PRY2205_ROL_P.
CREATE OR REPLACE PUBLIC SYNONYM PUB_ALUMNO FOR PRY2205_USER1.ALUMNO;
CREATE OR REPLACE PUBLIC SYNONYM PUB_CARRERA FOR PRY2205_USER1.CARRERA;
CREATE OR REPLACE PUBLIC SYNONYM PUB_LIBRO FOR PRY2205_USER1.LIBRO;
CREATE OR REPLACE PUBLIC SYNONYM PUB_PRESTAMO FOR PRY2205_USER1.PRESTAMO;
CREATE OR REPLACE PUBLIC SYNONYM PUB_VALOR_MULTA FOR PRY2205_USER1.VALOR_MULTA_PRESTAMO;
CREATE OR REPLACE PUBLIC SYNONYM PUB_REBAJA_MULTA FOR PRY2205_USER1.REBAJA_MULTA;
CREATE OR REPLACE PUBLIC SYNONYM PUB_DETALLE_PRESTAMO FOR PRY2205_USER1.DETALLE_PRESTAMO_MENSUAL;

/*=============================================================================
  BLOQUE 5 - USUARIO PRY2205_USER2
  CASO 2: SECUENCIA Y GENERACIÓN DEL INFORME DETALLE MENSUAL.

  La secuencia proporciona el correlativo incremental de cada registro.
  El período se determina dinámicamente: comprende los préstamos iniciados
  durante el mismo mes calendario del año anterior al momento de ejecución.
  FECHA_PROCESO identifica el mes y año en que se genera el informe.
=============================================================================*/
CREATE SEQUENCE SEQ_DET_PRESTAMO_MENSUAL
  START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;

-- Inserción basada en una consulta SELECT que relaciona préstamos, alumnos,
-- carreras y libros. La diferencia entre FECHA_ENTREGA y FECHA_TERMINO determina
-- los días de atraso; cuando no existe fecha de entrega registrada, SYSDATE
-- permite calcular el atraso vigente. Una subconsulta identifica el tramo de
-- multa aplicable y la rebaja se obtiene desde la tabla de convenios por carrera.
INSERT INTO PUB_DETALLE_PRESTAMO
(
  CORRELATIVO,
  FECHA_PROCESO,
  PRESTAMOID,
  LIBRO,
  EJEMPLARID,
  ALUMNO,
  CARRERA,
  DIAS_ATRASO_DEVOLUCION,
  VALOR_MULTA
)
SELECT
  SEQ_DET_PRESTAMO_MENSUAL.NEXTVAL AS CORRELATIVO,
  TO_CHAR(SYSDATE, 'MM/YYYY') AS FECHA_PROCESO,
  Q.PRESTAMOID AS PRESTAMOID,
  Q.LIBRO AS LIBRO,
  Q.EJEMPLARID AS EJEMPLARID,
  Q.ALUMNO AS ALUMNO,
  Q.CARRERA AS CARRERA,
  Q.DIAS_ATRASO AS DIAS_ATRASO_DEVOLUCION,
  CASE
    WHEN Q.DIAS_ATRASO <= 0 THEN 0
    ELSE ROUND(Q.MULTA_BASE * (1 - NVL(Q.PORC_REBAJA, 0) / 100))
  END AS VALOR_MULTA
FROM
(
  SELECT
    P.PRESTAMOID,
    L.NOMBRE_LIBRO AS LIBRO,
    P.EJEMPLARID,
    INITCAP(A.NOMBRE || ' ' || A.APATERNO || ' ' || A.AMATERNO) AS ALUMNO,
    C.DESCRIPCION AS CARRERA,
    GREATEST(TRUNC(NVL(P.FECHA_ENTREGA, SYSDATE)) - TRUNC(P.FECHA_TERMINO), 0) AS DIAS_ATRASO,
    NVL((
      SELECT MAX(VM.VALOR_MULTA)
      FROM PUB_VALOR_MULTA VM
      WHERE GREATEST(TRUNC(NVL(P.FECHA_ENTREGA, SYSDATE)) - TRUNC(P.FECHA_TERMINO), 0)
            BETWEEN VM.CANT_DIAS_INI AND VM.CANT_DIAS_TER
    ), 0) AS MULTA_BASE,
    NVL(RM.PORC_REBAJA_MULTA, 0) AS PORC_REBAJA
  FROM PUB_PRESTAMO P
  INNER JOIN PUB_ALUMNO A
    ON A.ALUMNOID = P.ALUMNOID
  INNER JOIN PUB_CARRERA C
    ON C.CARRERAID = A.CARRERAID
  INNER JOIN PUB_LIBRO L
    ON L.LIBROID = P.LIBROID
  LEFT JOIN PUB_REBAJA_MULTA RM
    ON RM.CARRERAID = C.CARRERAID
  WHERE P.FECHA_INICIO >= ADD_MONTHS(TRUNC(SYSDATE, 'MM'), -12)
    AND P.FECHA_INICIO <  ADD_MONTHS(TRUNC(SYSDATE, 'MM'), -11)
) Q
ORDER BY Q.PRESTAMOID;

COMMIT;

-- Consulta de control de los registros generados en el período actual.
-- El orden ascendente por CORRELATIVO permite comprobar la secuencia de carga.
SELECT
  CORRELATIVO AS CORRELATIVO,
  FECHA_PROCESO AS FECHA_PROCESO,
  PRESTAMOID AS PRESTAMO,
  LIBRO AS LIBRO,
  EJEMPLARID AS EJEMPLAR,
  ALUMNO AS ALUMNO,
  CARRERA AS CARRERA,
  DIAS_ATRASO_DEVOLUCION AS DIAS_ATRASO,
  NVL(VALOR_MULTA, 0) AS VALOR_MULTA
FROM PUB_DETALLE_PRESTAMO
WHERE FECHA_PROCESO = TO_CHAR(SYSDATE, 'MM/YYYY')
ORDER BY CORRELATIVO;

/*=============================================================================
  BLOQUE 6 - USUARIO PRY2205_USER1
  CASO 3.1: CONSTRUCCIÓN DE LA VISTA DE RESUMEN MENSUAL.

  La vista consolida los registros de DETALLE_PRESTAMO_MENSUAL por período y
  carrera. Las funciones de grupo calculan alumnos que solicitaron libros,
  devoluciones dentro y fuera de plazo y el monto total de multas. Una
  subconsulta correlacionada obtiene la cantidad total de alumnos matriculados
  en cada carrera desde la tabla ALUMNO. El acceso a las tablas se realiza
  mediante sinónimos privados definidos en el Caso 1.
=============================================================================*/
CREATE OR REPLACE VIEW VW_RESUMEN_PRESTAMO_MENSUAL AS
SELECT
  ROW_NUMBER() OVER (ORDER BY D.FECHA_PROCESO, C.DESCRIPCION) AS CORRELATIVO,
  D.FECHA_PROCESO AS FECHA_PROCESO,
  C.DESCRIPCION AS CARRERA,
  (SELECT COUNT(*)
   FROM S_ALUMNO A2
   WHERE A2.CARRERAID = C.CARRERAID) AS TOTAL_ALUMNOS_CARRERA,
  COUNT(DISTINCT D.ALUMNO) AS TOTAL_ALUMNOS_SOLIC_LIBRO,
  COUNT(DISTINCT CASE
    WHEN D.DIAS_ATRASO_DEVOLUCION = 0 THEN D.ALUMNO
  END) AS TOTAL_DEVOL_EN_PLAZO,
  COUNT(DISTINCT CASE
    WHEN D.DIAS_ATRASO_DEVOLUCION > 0 THEN D.ALUMNO
  END) AS TOTAL_DEVOL_FUERA_PLAZO,
  NVL(SUM(D.VALOR_MULTA), 0) AS VALOR_TOTAL_MULTA
FROM S_DETALLE_PRESTAMO D
INNER JOIN S_CARRERA C
  ON C.DESCRIPCION = D.CARRERA
GROUP BY D.FECHA_PROCESO, C.CARRERAID, C.DESCRIPCION;

-- Consulta de verificación de la vista. Los resultados se presentan por
-- nombre de carrera en orden ascendente, conforme al requerimiento del informe.
SELECT
  CORRELATIVO,
  FECHA_PROCESO,
  CARRERA,
  TOTAL_ALUMNOS_CARRERA,
  TOTAL_ALUMNOS_SOLIC_LIBRO,
  TOTAL_DEVOL_EN_PLAZO,
  TOTAL_DEVOL_FUERA_PLAZO,
  VALOR_TOTAL_MULTA
FROM VW_RESUMEN_PRESTAMO_MENSUAL
ORDER BY CARRERA ASC, FECHA_PROCESO ASC;

/*=============================================================================
  BLOQUE 7 - USUARIO PRY2205_USER1
  CASO 3.2: ANÁLISIS DEL PLAN DE EJECUCIÓN Y CREACIÓN DE ÍNDICES.

  Se obtiene inicialmente el plan de ejecución de una consulta sobre la vista.
  Luego se crea un índice compuesto sobre las columnas utilizadas para filtrar
  el período y agrupar por carrera; se actualizan las estadísticas y se obtiene
  un segundo plan para comparar el método de acceso y el costo estimado.
  La elección final del acceso corresponde al optimizador de Oracle. En tablas
  pequeñas o con baja selectividad puede mantenerse un recorrido completo,
  aunque exista un índice disponible.
=============================================================================*/
-- Plan de ejecución previo a la creación del índice. El identificador permite
-- recuperar el resultado específico mediante DBMS_XPLAN.DISPLAY.
EXPLAIN PLAN SET STATEMENT_ID = 'PLAN_SIN_INDICE' FOR
SELECT
  CORRELATIVO, FECHA_PROCESO, CARRERA,
  TOTAL_ALUMNOS_CARRERA, TOTAL_ALUMNOS_SOLIC_LIBRO,
  TOTAL_DEVOL_EN_PLAZO, TOTAL_DEVOL_FUERA_PLAZO, VALOR_TOTAL_MULTA
FROM VW_RESUMEN_PRESTAMO_MENSUAL
WHERE FECHA_PROCESO = TO_CHAR(SYSDATE, 'MM/YYYY')
ORDER BY CARRERA;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'PLAN_SIN_INDICE', 'BASIC +PREDICATE +COST'));

-- Índice compuesto alineado con el predicado de período y la columna de
-- agrupación por carrera utilizada por la vista.
CREATE INDEX IDX_DET_PRESTAMO_PER_CAR
  ON DETALLE_PRESTAMO_MENSUAL (FECHA_PROCESO, CARRERA);

-- Recopilación de estadísticas de tabla e índices para que el optimizador
-- disponga de información actualizada al seleccionar el plan de ejecución.
BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'DETALLE_PRESTAMO_MENSUAL', CASCADE => TRUE);
END;
/

EXPLAIN PLAN SET STATEMENT_ID = 'PLAN_CON_INDICE' FOR
SELECT
  CORRELATIVO, FECHA_PROCESO, CARRERA,
  TOTAL_ALUMNOS_CARRERA, TOTAL_ALUMNOS_SOLIC_LIBRO,
  TOTAL_DEVOL_EN_PLAZO, TOTAL_DEVOL_FUERA_PLAZO, VALOR_TOTAL_MULTA
FROM VW_RESUMEN_PRESTAMO_MENSUAL
WHERE FECHA_PROCESO = TO_CHAR(SYSDATE, 'MM/YYYY')
ORDER BY CARRERA;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'PLAN_CON_INDICE', 'BASIC +PREDICATE +COST'));

-- Verificación del estado y visibilidad del índice en el diccionario de datos.
SELECT INDEX_NAME, TABLE_NAME, STATUS, VISIBILITY
FROM USER_INDEXES
WHERE TABLE_NAME = 'DETALLE_PRESTAMO_MENSUAL'
ORDER BY INDEX_NAME;

/*=============================================================================
  FIN DEL SCRIPT
  Los resultados de DBMS_XPLAN correspondientes a PLAN_SIN_INDICE y
  PLAN_CON_INDICE constituyen la evidencia comparativa del análisis de
  optimización. La efectividad del índice debe evaluarse según el plan real
  generado por la versión y las estadísticas de la instancia Oracle utilizada.
=============================================================================*/
