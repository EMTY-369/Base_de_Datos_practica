--PREGUNTA 1

CREATE OR REPLACE FUNCTION  FN_ES_FAMILIAR 
(p_nro_documento1 VARCHAR2, p_nro_documento2 VARCHAR2)
RETURN VARCHAR2
IS
    v_pasajero_id1       NUMBER;
    v_pasajero_id2       NUMBER;
    v_n_vinculo          NUMBER;
BEGIN
    SELECT  PASAJERO_ID
    INTO    v_pasajero_id1
    FROM    AP_PASAJEROS
    WHERE   NRO_DOCUMENTO=p_nro_documento1;
    
    SELECT  PASAJERO_ID
    INTO    v_pasajero_id2
    FROM    AP_PASAJEROS
    WHERE   NRO_DOCUMENTO=p_nro_documento2;
    
    SELECT  COUNT(*)
    INTO    v_n_vinculo
    FROM    AP_PARENTESCOS
    WHERE   (PASAJERO_ID=v_pasajero_id1 AND PARIENTE_ID=v_pasajero_id2) OR
            (PASAJERO_ID=v_pasajero_id2 AND PARIENTE_ID=v_pasajero_id1);
            
    IF  v_n_vinculo=0 THEN
        RETURN 'NO';
    ELSE
        RETURN 'SI';
    END IF;
    
END FN_ES_FAMILIAR;
/

SELECT FN_ES_FAMILIAR('45678901', '10293847') FROM DUAL;

SELECT FN_ES_FAMILIAR('USA123456', '23456789') FROM DUAL;

--PREGUNTA 2

SET SERVEROUTPUT ON;
CREATE OR REPLACE PROCEDURE   SP_VALIDAR_TRIPULACION_VUELO
(p_cod_vuelo CHAR)
IS
    v_n_pilotos     NUMBER;
    v_n_tripCabina  NUMBER;
BEGIN
    SELECT  COUNT(*)
    INTO    v_n_pilotos
    FROM    AP_EMPLEADOS_VUELOS EV, AP_EMPLEADOS E, AP_CARGOS C, AP_VUELOS V
    WHERE   EV.EMPLEADO_ID=E.EMPLEADO_ID AND E.CARGO_ID=C.CARGO_ID
            AND V.VUELO_ID=EV.VUELO_ID
            AND DETALLE_CARGO IN ('Piloto','Pilota') 
            AND V.VUELO_ID=p_cod_vuelo;
    
    SELECT  COUNT(*)
    INTO    v_n_tripCabina
    FROM    AP_EMPLEADOS_VUELOS EV, AP_EMPLEADOS E, AP_CARGOS C, AP_VUELOS V
    WHERE   EV.EMPLEADO_ID=E.EMPLEADO_ID AND E.CARGO_ID=C.CARGO_ID
            AND V.VUELO_ID=EV.VUELO_ID
            AND DETALLE_CARGO IN ('Jefe de Cabina', 'Jefa de Cabina', 'Aeromozo', 'Aeromoza')
            AND V.VUELO_ID=p_cod_vuelo;
   
   IF (v_n_pilotos=0 OR v_n_tripCabina=0) THEN
        DBMS_OUTPUT.PUT_LINE('Vuelo ' || p_cod_vuelo || ' NO cumple con los requisitos mínimos: ');
        IF v_n_pilotos=0 THEN
            DBMS_OUTPUT.PUT_LINE('- Falta PILOTO');
        END IF;
        IF v_n_tripCabina=0 THEN
            DBMS_OUTPUT.PUT_LINE('- Falta JEFE DE CABINA');
        END IF;
    ELSE
        DBMS_OUTPUT.PUT_LINE('Vuelo ' || p_cod_vuelo || ' cuenta con tripulación mínima');
    END IF;

END SP_VALIDAR_TRIPULACION_VUELO;
/
EXEC SP_VALIDAR_TRIPULACION_VUELO('LA2201');

EXEC SP_VALIDAR_TRIPULACION_VUELO('UA4501');


--PREGUNTA 3

CREATE OR REPLACE PROCEDURE  SP_DATOS_VUELO
(p_cod_vuelo CHAR)
IS
    v_nro_placa         AP_AVIONES.NRO_PLACA%type;
    v_modelo            AP_AVIONES.MODELO%type;
    v_marca             AP_MARCAS.DESCRIPCION%type;
    v_aeropuertoID1     AP_AEROPUERTOS.AEROPUERTO_ID%type;
    v_aeropuertoID2     AP_AEROPUERTOS.AEROPUERTO_ID%type;
    v_date1             AP_VUELOS.FECHA_HORA_PARTIDA%type;
    v_date2             AP_VUELOS.FECHA_HORA_PARTIDA%type;
    v_aeropuerto1       AP_AEROPUERTOS.NOMBRE%type;
    v_aeropuerto2       AP_AEROPUERTOS.NOMBRE%type;
    v_ciudad1           AP_CIUDADES.NOMBRE_CIUDAD%type;
    v_ciudad2           AP_CIUDADES.NOMBRE_CIUDAD%type;
BEGIN
    SELECT  V.AEROPUERTO_PARTIDA_ID, V.AEROPUERTO_LLEGADA_ID,
            V.FECHA_HORA_PARTIDA, V.FECHA_HORA_LLEGADA,
            A.NRO_PLACA, A.MODELO, M.DESCRIPCION
    INTO    v_aeropuertoID1, v_aeropuertoID2, v_date1, v_date2,
            v_nro_placa, v_modelo, v_marca
    FROM    AP_VUELOS V, AP_AVIONES A, AP_MARCAS M
    WHERE   V.AVION_ID=A.AVION_ID AND A.MARCA_ID=M.MARCA_ID AND
            V.VUELO_ID=p_cod_vuelo;
    
    SELECT  A.NOMBRE, C.NOMBRE_CIUDAD
    INTO    v_aeropuerto1, v_ciudad1
    FROM    AP_AEROPUERTOS A, AP_CIUDADES C
    WHERE   A.CIUDAD_ID=C.CIUDAD_ID AND A.AEROPUERTO_ID=v_aeropuertoID1;
    
    SELECT  A.NOMBRE, C.NOMBRE_CIUDAD
    INTO    v_aeropuerto2, v_ciudad2
    FROM    AP_AEROPUERTOS A, AP_CIUDADES C
    WHERE   A.CIUDAD_ID=C.CIUDAD_ID AND A.AEROPUERTO_ID=v_aeropuertoID2;
    
    DBMS_OUTPUT.PUT_LINE('Código vuelo: ' || p_cod_vuelo);
    DBMS_OUTPUT.PUT_LINE('Datos del avión');
    DBMS_OUTPUT.PUT_LINE('-------------------');
    DBMS_OUTPUT.PUT_LINE('Marca: ' || v_marca);
    DBMS_OUTPUT.PUT_LINE('Placa: ' || v_nro_placa);
    DBMS_OUTPUT.PUT_LINE('Modelo: ' || v_modelo);
    DBMS_OUTPUT.PUT_LINE('Datos del vuelo');
    DBMS_OUTPUT.PUT_LINE('-------------------');
    DBMS_OUTPUT.PUT_LINE('Lugar origen: ' || v_ciudad1 || ' - ' || v_aeropuerto1);
    DBMS_OUTPUT.PUT_LINE('Fecha partida: ' || TO_CHAR(v_date1, 'DD/MM/YYYY HH24:MI:SS'));
    DBMS_OUTPUT.PUT_LINE('Lugar origen: ' || v_ciudad2 || ' - ' || v_aeropuerto2);
    DBMS_OUTPUT.PUT_LINE('Fecha partida: ' || TO_CHAR(v_date2, 'DD/MM/YYYY HH24:MI:SS'));
    
END SP_DATOS_VUELO;
/

EXEC SP_DATOS_VUELO('AV3002');
EXEC SP_DATOS_VUELO('CM1001');

--PREGUNTA 4

CREATE OR REPLACE FUNCTION FN_OBTENER_MANTENIMIENTO (p_nro_placa  NUMBER)
RETURN  VARCHAR2
IS
    v_mantenimiento     AP_TIPOS_MANTENIMIENTO.DESCRIPCION%type;
    v_n_mantenimientos  NUMBER;
BEGIN
    SELECT  COUNT(*)
    INTO    v_n_mantenimientos
    FROM    AP_AVIONES A, AP_MANT_AVIONES M
    WHERE   A.AVION_ID=M.AVION_ID
            AND A.NRO_PLACA=p_nro_placa;
    
    IF  (v_n_mantenimientos=0)  THEN
        RETURN 'No se encontró mantenimiento para la placa ' || p_nro_placa;
    END IF;
    
    SELECT  DESCRIPCION
    INTO    v_mantenimiento
    FROM    AP_AVIONES A, AP_MANT_AVIONES M, AP_TIPOS_MANTENIMIENTO T
    WHERE   A.AVION_ID=M.AVION_ID AND M.TIPO_MANTENIMIENTO_ID=T.TIPO_MANTENIMIENTO_ID
            AND A.NRO_PLACA=p_nro_placa;
    
    RETURN 'Se realizó un mantenimiento ' || v_mantenimiento || ' al avión de placa ' || p_nro_placa; 
END FN_OBTENER_MANTENIMIENTO;
/

select FN_OBTENER_MANTENIMIENTO(44556) from dual;
select FN_OBTENER_MANTENIMIENTO(44356) from dual;

