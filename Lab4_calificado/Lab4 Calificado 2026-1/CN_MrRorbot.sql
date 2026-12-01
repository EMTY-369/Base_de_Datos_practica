--Pregunta 1
SET SERVEROUTPUT ON;

CREATE OR REPLACE PROCEDURE SP_IMPRIMIR_DETALLE_PEDIDO
(p_id_pedido NUMBER, p_id_cliente NUMBER)
IS
    CURSOR c_pedidos IS
        SELECT  M.NOMBRE_COMERCIAL, D.TALLA, D.CANTIDAD_PARES
        FROM    COM_DETALLES_PEDIDOS D, CAT_MODELOS M
        WHERE   d.pedido_id = p_id_pedido and D.MODELO_ID=M.MODELO_ID
        ORDER BY D.TALLA, D.CANTIDAD_PARES;

    v_razon_social       COM_CLIENTES.RAZON_SOCIAL%TYPE;
    v_fecha_creacion     COM_PEDIDOS.FECHA_CREACION%TYPE;
    v_estado             COM_PEDIDOS.ESTADO%TYPE;
    v_observaciones      COM_PEDIDOS.OBSERVACIONES%TYPE;
    v_cant_pro      NUMBER := 0;
BEGIN
    SELECT  C.RAZON_SOCIAL, P.FECHA_CREACION, P.ESTADO, P.OBSERVACIONES
    INTO    v_razon_social, v_fecha_creacion, v_estado, v_observaciones
    FROM    COM_CLIENTES C, COM_PEDIDOS P
    WHERE   C.CLIENTE_ID = p_id_cliente and P.PEDIDO_ID = p_id_pedido
            and C.CLIENTE_ID=P.CLIENTE_ID;
    
    DBMS_OUTPUT.PUT_LINE('Pedido Nro. ' || p_id_pedido);
    DBMS_OUTPUT.PUT_LINE('Razón social: ' || v_razon_social);
    DBMS_OUTPUT.PUT_LINE('Fecha de creación del pedido: ' || TO_CHAR(v_fecha_creacion, 'DD/MM/YYYY HH24:MI:SS'));
    DBMS_OUTPUT.PUT_LINE('Estado del pedido: ' || v_estado);
    DBMS_OUTPUT.PUT_LINE('Observaciones del pedido: ' || v_observaciones);
    DBMS_OUTPUT.PUT_LINE('---------------------- *** ----------------------');
    
    FOR v_reg IN c_pedidos LOOP
        v_cant_pro := v_cant_pro + 1;
        DBMS_OUTPUT.PUT_LINE('Producto Nro: ' || v_cant_pro);
        DBMS_OUTPUT.PUT_LINE('Nombre del modelo: ' || v_reg.NOMBRE_COMERCIAL);
        DBMS_OUTPUT.PUT_LINE('Talla: ' || v_reg.TALLA);
        DBMS_OUTPUT.PUT_LINE('Cantidad de productos: ' || v_reg.CANTIDAD_PARES);
    END LOOP;
END;
/

EXEC sp_imprimir_detalle_pedido(7001, 101);

-- Pregunta 2

DECLARE
    v_orden_compra_id       COM_ORDENES_COMPRA.ORDEN_COMP_ID%type := 10002;
    v_n                     NUMBER := 0;
    v_n_conforme            NUMBER := 0;
    v_n_onservado           NUMBER := 0;
    CURSOR c_produc IS
        SELECT  E.NRO_GUIA_REMISION, E.CONFORMIDAD, P.RAZON_SOCIAL, M.DESCRIPCION,
                E.FECHA_ENTREGA
        FROM    COM_ENTREGAS_PROVEEDOR E, COM_PROVEEDORES P, ALM_MATERIAS_PRIMAS M,
                COM_DETALLES_ORDENES_COMP D, COM_ORDENES_COMPRA O
        WHERE   O.ORDEN_COMP_ID = v_orden_compra_id AND O.PROVEEDOR_ID = P.PROVEEDOR_ID
                AND O.ORDEN_COMP_ID = D.ORDEN_COMP_ID AND D.MATERIA_PRIMA_ID = M.MATERIA_PRIMA_ID
                AND O.ORDEN_COMP_ID = E.ORDEN_COMP_ID
        ORDER BY    E.FECHA_ENTREGA;
BEGIN
    
    FOR v_reg IN c_produc LOOP
        v_n := v_n + 1;
        
        DBMS_OUTPUT.PUT_LINE('Producto Nro: ' || v_n);
        DBMS_OUTPUT.PUT_LINE('Nro guia de remisión: ' || v_reg.NRO_GUIA_REMISION);
        DBMS_OUTPUT.PUT_LINE('Estado de entrega del proveedor: ' || v_reg.conformidad);
        DBMS_OUTPUT.PUT_LINE('Proveedor: ' || v_reg.razon_social);
        DBMS_OUTPUT.PUT_LINE('Materia prima: ' || v_reg.descripcion);
        DBMS_OUTPUT.PUT_LINE('Fecha de entrega: ' || TO_CHAR(v_reg.fecha_entrega, 'DD/MM/YYYY HH24:MI:SS'));
        
        IF v_reg.conformidad = 'CONFORME' THEN 
            v_n_conforme := v_n_conforme + 1;
        ELSIF v_reg.conformidad = 'OBSERVADO' THEN
            v_n_onservado := v_n_onservado + 1;
        END IF;
    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE('Existe ' || v_n_conforme || ' productos conforme de un total de ' || v_n || ' productos.');
    DBMS_OUTPUT.PUT_LINE('Existe ' || v_n_onservado || ' productos observados de un total de ' || v_n || ' productos.');
END;
/

--Pregunta 3

CREATE OR REPLACE PROCEDURE SP_CANCELAR_PEDIDO
(p_id_pedido    NUMBER)
IS
    PEDIDO_FINALIZADO       EXCEPTION;
    EXISTEN_ORD_PROD        EXCEPTION;
    v_estado                COM_PEDIDOS.ESTADO%type;
    v_n                     NUMBER;
BEGIN
    SELECT  ESTADO    INTO    v_estado
    FROM    COM_PEDIDOS
    WHERE   PEDIDO_ID=p_id_pedido;
    
    IF v_estado IN ('COMPLETADO', 'CANCELADO') THEN
        raise PEDIDO_FINALIZADO;
    END IF;
    
    SELECT  COUNT(*)       INTO    v_n
    FROM    PRD_ORDENES_PRODUCCION
    WHERE   PEDIDO_ID=p_id_pedido and ESTADO in ('PLANIFICADA','EN_PRODUCCION');
    
    IF v_n>0    THEN
        raise EXISTEN_ORD_PROD;
    END IF;
    
    UPDATE  COM_PEDIDOS
    SET     ESTADO = 'CANCELADO'
    WHERE   PEDIDO_ID = p_id_pedido;
    
    DBMS_OUTPUT.PUT_LINE('El pedido ' || p_id_pedido || ' fue cancelado correctamente.');
    
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('El pedido ' || p_id_pedido || ' no existe.');
    WHEN PEDIDO_FINALIZADO THEN
        DBMS_OUTPUT.PUT_LINE('No se puede cancelar el pedido ' || p_id_pedido || ' porque su estado es ' || v_estado || '.');
    WHEN EXISTEN_ORD_PROD THEN
        DBMS_OUTPUT.PUT_LINE('No se puede cancelar el pedido ' || p_id_pedido || ' porque tiene órdenes de producción activas.');
END SP_CANCELAR_PEDIDO;
/
    
    
EXEC sp_cancelar_pedido(7008);

EXEC sp_cancelar_pedido(7006);

EXEC sp_cancelar_pedido(7003);

EXEC sp_cancelar_pedido(7999);

--Pregunta 4

CREATE OR REPLACE PROCEDURE sp_validar_stock
(p_id_mat_prima     NUMBER, p_cantidad  NUMBER)
IS
    v_mat_prima         ALM_MATERIAS_PRIMAS%ROWTYPE;
    INVALID_CANT        EXCEPTION;
    STOCK_INSUFICIENTE  EXCEPTION;
BEGIN
    IF p_cantidad IS NULL or p_cantidad<=0 THEN
        RAISE INVALID_CANT;
    END IF;
    
    SELECT  *
    INTO    v_mat_prima
    FROM    ALM_MATERIAS_PRIMAS
    WHERE   MATERIA_PRIMA_ID = p_id_mat_prima;
    
    IF  p_cantidad>v_mat_prima.STOCK_ACTUAL THEN
        RAISE STOCK_INSUFICIENTE;
    END IF;
    
    DBMS_OUTPUT.PUT_LINE('Materia prima: ' || v_mat_prima.DESCRIPCION);
    DBMS_OUTPUT.PUT_LINE('Stock disponible: ' || v_mat_prima.STOCK_ACTUAL || v_mat_prima.UNIDAD_MEDIDA);
    DBMS_OUTPUT.PUT_LINE('La cantidad requerida de ' || p_cantidad  || v_mat_prima.UNIDAD_MEDIDA || ' puede ser atentida.');
    
EXCEPTION
    WHEN INVALID_CANT THEN
        DBMS_OUTPUT.PUT_LINE('La cantidad requerida debe ser mayor que cero.');
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('La materia prima ' || p_id_mat_prima || ' no existe.');
    WHEN STOCK_INSUFICIENTE THEN
        DBMS_OUTPUT.PUT_LINE('Stock insuficiente para ' || v_mat_prima.DESCRIPCION || '.');
        DBMS_OUTPUT.PUT_LINE('Disponible: ' || v_mat_prima.STOCK_ACTUAL || v_mat_prima.UNIDAD_MEDIDA);
        DBMS_OUTPUT.PUT_LINE('Requerido: ' || p_cantidad || v_mat_prima.UNIDAD_MEDIDA);
END sp_validar_stock;
/

EXEC sp_validar_stock(501, 100); 

EXEC sp_validar_stock(501, 400);

EXEC sp_validar_stock(501, 0);

EXEC sp_validar_stock(999, 10); 


--Pregunta 5

CREATE OR REPLACE PROCEDURE SP_CLIENTES_EJECUTIVO
(p_id_ejecutivo     NUMBER)
IS
    v_suma_total        NUMBER := 0;
    v_mayor             NUMBER := -1;
    v_name_ejecutivo    VARCHAR2(120);
    v_name_mayor        COM_CLIENTES.RAZON_SOCIAL%type;
    v_monto             CAT_MODELOS.PRECIO_MAYOR%type;
    CURSOR c_clientes   IS
        SELECT  CLIENTE_ID, RAZON_SOCIAL
        FROM    COM_CLIENTES
        WHERE   EJECUTIVO_ID = p_id_ejecutivo;
BEGIN
    SELECT  NOMBRES || APELLIDOS    INTO   v_name_ejecutivo
    FROM    COM_EJECUTIVOS
    WHERE   EJECUTIVO_ID = p_id_ejecutivo;
    
    DBMS_OUTPUT.PUT_LINE('====================================================');
    DBMS_OUTPUT.PUT_LINE('REPORTE DE VENTAS POR EJECUTIVO');
    DBMS_OUTPUT.PUT_LINE('====================================================');
    DBMS_OUTPUT.PUT_LINE('Ejecutivo: ' || v_name_ejecutivo);
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('Cliente:                           Ventas: S/');
    
    FOR v_reg IN c_clientes LOOP
    
        SELECT  NVL(SUM(M.PRECIO_MAYOR*D.CANTIDAD_PARES), 0) monto
        INTO    v_monto
        FROM    COM_DETALLES_PEDIDOS D, CAT_MODELOS M, COM_PEDIDOS P
        WHERE   P.CLIENTE_ID = v_reg.CLIENTE_ID and P.PEDIDO_ID = D.PEDIDO_ID and
                D.MODELO_ID = M.MODELO_ID and P.ESTADO = 'COMPLETADO'
        ORDER BY    monto;
        
        DBMS_OUTPUT.PUT_LINE(RPAD(v_reg.RAZON_SOCIAL, 45) || 'S/ ' || v_monto);
        v_suma_total := v_suma_total + v_monto;
        IF v_monto > v_mayor THEN
            v_mayor := v_monto;
            v_name_mayor := v_reg.RAZON_SOCIAL;
        END IF;
            
    END LOOP;
    DBMS_OUTPUT.PUT_LINE('Monto total del ejecutivo: S/ ' || v_suma_total);
    DBMS_OUTPUT.PUT_LINE('Cliente con mayor venta: ' || v_name_mayor);
    DBMS_OUTPUT.PUT_LINE('Monto mayor: S/ ' || v_mayor);
END SP_CLIENTES_EJECUTIVO;
/

EXEC SP_CLIENTES_EJECUTIVO(3);
                
--Pregunta 6


    