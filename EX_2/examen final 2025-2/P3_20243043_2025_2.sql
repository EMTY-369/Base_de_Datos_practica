-- Pregunta 3

-- P3a

CREATE OR REPLACE FUNCTION FN_ESPECIALIDAD_MAS_CITAS
(p_mes  NUMBER, p_anio  NUMBER)
RETURN  VARCHAR2    IS
    CURSOR c_max_citas IS
        SELECT  P.ESPECIALIDAD_ID, COUNT(*) AS CANT
        FROM    CITAS_MEDICAS C, PERSONALES_MEDICOS P
        WHERE   C.PERSONAL_ID = P.PERSONAL_ID AND EXTRACT(YEAR FROM C.FECHA_CITA) = p_anio
                AND EXTRACT(MONTH FROM C.FECHA_CITA) = p_mes
        GROUP BY P.ESPECIALIDAD_ID
        ORDER BY CANT DESC;
    v_max_cant      NUMBER;
    v_id_espe       NUMBER;
    v_max_espe      ESPECIALIDADES.DENOMINACION%TYPE;
BEGIN
    OPEN c_max_citas;
    FETCH c_max_citas INTO v_id_espe, v_max_cant;
    IF c_max_citas%NOTFOUND OR v_max_cant=0 THEN
        v_max_espe := 'NO EXISTE';
    ELSE 
        SELECT DENOMINACION INTO v_max_espe
        FROM    ESPECIALIDADES
        WHERE   ESPECIALIDAD_ID=v_id_espe;
    END IF;
    CLOSE c_max_citas;
    RETURN v_max_espe;
END FN_ESPECIALIDAD_MAS_CITAS;
/

SET SERVEROUTPUT ON;
DECLARE
    v_resultado     VARCHAR2(100);
BEGIN
    v_resultado := FN_ESPECIALIDAD_MAS_CITAS(5, 2025);
    dbms_output.put_line('La especialidad con más citas es: ' || v_resultado);
    v_resultado := FN_ESPECIALIDAD_MAS_CITAS(7, 2024);
    dbms_output.put_line('La especialidad con más citas es: ' || v_resultado);
END;
/

-- P3b

CREATE OR REPLACE PROCEDURE SP_REPORTE_ESPECIALIDAD
(p_nombre_espe      VARCHAR2)   IS
    CURSOR  c_reporte   IS
        SELECT  P.PERSONAL_ID, P.NOMBRE || ' ' || P.APELLIDOS AS NOMBRE_COMPLETO
        FROM    ESPECIALIDADES E, PERSONALES_MEDICOS P
        WHERE   P.ESPECIALIDAD_ID = E.ESPECIALIDAD_ID AND
                UPPER(p_nombre_espe) = UPPER(E.DENOMINACION);
    CURSOR  c_pacientes(cp_personal_id  NUMBER)  IS
        SELECT  P.NOMBRE || ' ' || P.PRIMER_APELLIDO AS NOMBRE_COMPLETO, C.FECHA_CITA
        FROM    CITAS_MEDICAS C, PACIENTES P
        WHERE   P.PACIENTE_ID = C.PACIENTE_ID AND C.PERSONAL_ID = cp_personal_id;
BEGIN   
    dbms_output.put_line('REPORTE DE ESPECIALIDAD: ' || UPPER(p_nombre_espe));
    dbms_output.put_line('-----------------------------------------------------');
    FOR r1 IN c_reporte LOOP
        dbms_output.put_line('Médico: ' || r1.NOMBRE_COMPLETO);
        dbms_output.put_line('Pacientes atendidos: ');
        FOR r2 IN c_pacientes(r1.PERSONAL_ID) LOOP
            dbms_output.put_line(LPAD('- ',6) || RPAD(r2.NOMBRE_COMPLETO, 25) || ' | Fecha: ' ||  TO_CHAR(r2.FECHA_CITA, 'DD/MM/YYYY'));
            dbms_output.new_line;
        END LOOP; 
    END LOOP;
END SP_REPORTE_ESPECIALIDAD;
/

EXEC SP_REPORTE_ESPECIALIDAD('Medicina General');


