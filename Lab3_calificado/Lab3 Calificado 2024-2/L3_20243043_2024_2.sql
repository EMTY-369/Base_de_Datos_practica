--PREGUNTA 1

CREATE OR REPLACE FUNCTION  fn_total_buses_tipo (p_tipo_bus  CHAR)
RETURN  NUMBER
IS
    v_n_buses   NUMBER;
    v_n_tipo    NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO   v_n_tipo
    FROM   TIPO_BUS
    WHERE  id_tipo_bus=p_tipo_bus;
    
    IF  v_n_tipo=0  THEN
        RETURN 0;
    END IF;
    
    SELECT  NVL(SUM(CANTIDAD), 0)
    INTO    v_n_buses
    FROM    DETALLE_ORD_PEDIDO
    WHERE   id_tipo_bus=p_tipo_bus;
    
    RETURN  v_n_buses;
END fn_total_buses_tipo;
/

SELECT  fn_total_buses_tipo(1)  FROM DUAL;
SELECT  fn_total_buses_tipo(5)  FROM DUAL;
SELECT  fn_total_buses_tipo(999)  FROM DUAL;

--PREGUNTA 2
    
CREATE OR REPLACE FUNCTION  fn_eficiencia_entrega_sede (p_id_sede CHAR)
RETURN  NUMBER
IS
    v_existe_sede           NUMBER;
    v_ordenes_total         NUMBER;
    v_porcentaje            NUMBER;
BEGIN
    SELECT  COUNT(*)
    INTO    v_existe_sede
    FROM    SEDE
    WHERE   ID_SEDE=p_id_sede;
    
    IF  v_existe_sede=0 THEN
        RETURN  0;
    END IF;
    
    SELECT  COUNT(*)
    INTO    v_ordenes_total
    FROM    ORDEN_PEDIDO
    WHERE   ID_SEDE=p_id_sede;
    
    IF  v_ordenes_total=0   THEN
        RETURN 0;
    END IF;
    
    SELECT  ROUND((COUNT(CASE WHEN fecha_entrega-fecha_registro<=30 THEN 1 END)/COUNT(*))*100, 0)
    INTO    v_porcentaje
    FROM    ORDEN_PEDIDO
    WHERE   ID_SEDE=p_id_sede AND fecha_entrega IS NOT NULL;
    
    IF  (v_porcentaje>=0 AND v_porcentaje<=100)  THEN
        RETURN  v_porcentaje;
    ELSE
        RETURN  0;
    END IF;
    
END fn_eficiencia_entrega_sede;
/

SELECT  fn_eficiencia_entrega_sede(1) FROM DUAL;
SELECT  fn_eficiencia_entrega_sede(7) FROM DUAL;
SELECT  fn_eficiencia_entrega_sede(999) FROM DUAL;

--PREGUNTA  3

SET SERVEROUTPUT ON;
CREATE OR REPLACE PROCEDURE sp_registrar_cliente 
(p_id_cliente CHAR, p_rs CHAR, p_ruc CHAR, p_telefono CHAR, p_correo CHAR, p_direccion CHAR)
IS
    v_n_id      NUMBER;
    v_imprimir  BOOLEAN;
BEGIN
    v_imprimir:=true;
    SELECT  COUNT(*)
    INTO    v_n_id
    FROM    CLIENTE
    WHERE   id_cliente=p_id_cliente;
    
    IF  v_n_id>0 THEN
        DBMS_OUTPUT.PUT_LINE('Error: El ID de cliente ' || p_id_cliente || ' ya existe');
        RETURN;
    END IF;
    
    IF p_rs is null THEN
        DBMS_OUTPUT.PUT_LINE('Error: La razón social es obligatoria');
        v_imprimir:=false;
    END IF;
    IF p_ruc is null THEN
        DBMS_OUTPUT.PUT_LINE('Error: El RUC es obligatorio');
        v_imprimir:=false;
    END IF;
    IF p_telefono is null THEN
        DBMS_OUTPUT.PUT_LINE('Error: El teléfono es obligatorio');
        v_imprimir:=false;
    END IF;
    IF p_correo is null THEN
        DBMS_OUTPUT.PUT_LINE('Error: El correo es obligatorio');
        v_imprimir:=false;
    END IF;
    
    IF v_imprimir THEN
        INSERT INTO CLIENTE
        VALUES (p_id_cliente, p_rs, p_ruc, p_telefono, p_correo, p_direccion);
        DBMS_OUTPUT.PUT_LINE('Cliente registrado exitosamente');
    END IF;
    
END sp_registrar_cliente;
/

EXEC sp_registrar_cliente(9, 'Transportes Express', '20505050505', '998877665', 'contact@express.com', 'Av. Principal 123');

EXEC sp_registrar_cliente(10, NULL, NULL, NULL, NULL, NULL);

EXEC sp_registrar_cliente(11, '', '', '', '', '');

EXEC sp_registrar_cliente(1, 'Nueva Empresa', '20606060606', '999999999', 'info@nueva.com', 'Calle Nueva 789');

--PREGUNTA 4

CREATE OR REPLACE PROCEDURE sp_cliente_mas_pedidos (p_anio  NUMBER)
IS
    v_pedidos_totales   NUMBER;
    v_anio_actual       NUMBER;
    v_id_cliente        CLIENTE.ID_CLIENTE%TYPE;
    v_n_pedidos         NUMBER;
BEGIN
    v_anio_actual:=EXTRACT(YEAR FROM SYSDATE);
    IF v_anio_actual<p_anio THEN
        DBMS_OUTPUT.PUT_LINE('Error: El año no puede ser futuro');
        RETURN;
    END IF;
    
    SELECT  COUNT(*)
    INTO    v_pedidos_totales
    FROM    ORDEN_PEDIDO
    WHERE   EXTRACT(YEAR FROM fecha_registro)=p_anio;
    
    IF  v_pedidos_totales=0 THEN
        DBMS_OUTPUT.PUT_LINE('No se encontraron pedidos en el año ' || p_anio);
        RETURN;
    END IF;
    
    SELECT  ID_CLIENTE, TOTAL
    INTO    v_id_cliente, v_n_pedidos
    FROM    (SELECT    ID_CLIENTE, COUNT(*) AS TOTAL
            FROM      ORDEN_PEDIDO
            WHERE     EXTRACT(YEAR FROM fecha_registro)=p_anio
            GROUP BY  ID_CLIENTE
            ORDER BY  COUNT(*) DESC)
    WHERE   ROWNUM=1;
    
    DBMS_OUTPUT.PUT_LINE('Cliente con más pedidos en ' || p_anio);
    DBMS_OUTPUT.PUT_LINE('ID Cliente: ' || v_id_cliente);
    DBMS_OUTPUT.PUT_LINE('Cantidad de pedidos: ' || v_n_pedidos);
    
END sp_cliente_mas_pedidos;
/

EXEC sp_cliente_mas_pedidos(2024);
EXEC sp_cliente_mas_pedidos(2000);
EXEC sp_cliente_mas_pedidos(2027);

--PRGUNTA 5

CREATE OR REPLACE PROCEDURE sp_total_buses_pedidos
(p_id_sede VARCHAR2, p_mes VARCHAR2, p_id_tipo VARCHAR2)
IS
    v_n_sedes     NUMBER;
    v_n_tipos     NUMBER;
    v_tipo        VARCHAR2(100);
    v_sede        VARCHAR2(100);
    v_total       NUMBER;
BEGIN
    SELECT  COUNT(*), TRIM(MAX(NOMBRE_SEDE))
    INTO    v_n_sedes, v_sede
    FROM    SEDE
    WHERE   TRIM(ID_SEDE)=p_id_sede;
    
    IF  v_n_sedes=0  THEN
        DBMS_OUTPUT.PUT_LINE('Error: La sede no existe');
        RETURN;
    END IF;
    
    SELECT  COUNT(*), TRIM(MAX(NOMBRE))
    INTO    v_n_tipos, v_tipo
    FROM    TIPO_BUS
    WHERE   TRIM(ID_TIPO_BUS)=p_id_tipo;
    
    IF  v_n_tipos=0  THEN
        DBMS_OUTPUT.PUT_LINE('Error: El tipo de bus no existe');
        RETURN;
    END IF;
    
    SELECT  NVL(SUM(D.CANTIDAD),0)
    INTO    v_total
    FROM    ORDEN_PEDIDO O, DETALLE_ORD_PEDIDO D
    WHERE   O.ID_ORDEN_PEDIDO=D.ID_ORDEN_PEDIDO AND
            TO_CHAR(FECHA_REGISTRO, 'MM/YYYY')=p_mes AND
            TRIM(O.ID_SEDE)=p_id_sede AND 
            TRIM(D.ID_TIPO_BUS)=p_id_tipo;
    
    DBMS_OUTPUT.PUT_LINE('REPORTE DE BUSES PEDIDOS');
    DBMS_OUTPUT.PUT_LINE('-------------------------------------');
    DBMS_OUTPUT.PUT_LINE('Sede: ' || v_sede);
    DBMS_OUTPUT.PUT_LINE('Periodo: ' || p_mes);
    DBMS_OUTPUT.PUT_LINE('Tipo de Bus: ' || v_tipo);
    DBMS_OUTPUT.PUT_LINE('Total pedidos: ' || v_total || ' unidades');
    
END sp_total_buses_pedidos;
/

EXEC sp_total_buses_pedidos(5, '03/2024', 1);
EXEC sp_total_buses_pedidos(999, '03/2024', 1);
EXEC sp_total_buses_pedidos(1, '03/2024', 999);
EXEC sp_total_buses_pedidos(1, '01/2023', 2);
    
    
