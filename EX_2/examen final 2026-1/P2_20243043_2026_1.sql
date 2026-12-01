-- Pregunta 2

-- P2a

CREATE OR REPLACE FUNCTION FN_VALOR_LINEA_POR_CLIENTE
(p_cliente_id   NUMBER, p_linea     VARCHAR2)
RETURN  NUMBER  IS
    CURSOR c_linea  IS
        SELECT  NVL(SUM(D.CANTIDAD_PARES*M.PRECIO_MAYOR), 0) as MONTO
        FROM    COM_PEDIDOS P
                JOIN    COM_DETALLES_PEDIDOS D ON D.PEDIDO_ID=P.PEDIDO_ID
                JOIN    CAT_MODELOS M ON M.MODELO_ID=D.MODELO_ID
        WHERE   P.CLIENTE_ID = p_cliente_id AND M.LINEA = p_linea
                AND P.ESTADO <> 'CANCELADO';
    v_monto     NUMBER;
BEGIN  
    OPEN c_linea;
    FETCH c_linea INTO v_monto;
    IF c_linea%NOTFOUND THEN
        v_monto := 0;
    END IF;
    CLOSE   c_linea;
    RETURN v_monto;
END FN_VALOR_LINEA_POR_CLIENTE;
/

SET SERVEROUTPUT ON;

DECLARE
    v_total NUMBER;
BEGIN
    v_total := FN_VALOR_LINEA_POR_CLIENTE(103, 'CABALLEROS');
    dbms_output.put_line('El monto total en pedidos es S/ ' || v_total);
    v_total := FN_VALOR_LINEA_POR_CLIENTE(101, 'DAMAS');
    dbms_output.put_line('El monto total en pedidos es S/ ' || v_total);
END;
/
-- P2b

CREATE OR REPLACE PROCEDURE PRC_REPORTE_PROVEEDORES
(p_porcentaje   NUMBER) 
IS
    CURSOR  c_prov  IS
        SELECT  PROVEEDOR_ID, DESC_VOLUMEN_PCT, RAZON_SOCIAL
        FROM    COM_PROVEEDORES
        WHERE   DESC_VOLUMEN_PCT > p_porcentaje AND ACTIVO = 1;
    CURSOR  c_lista(pc_prov_id  NUMBER) IS
        SELECT  P.PRECIO_UNITARIO, M.DESCRIPCION
        FROM    COM_PRECIOS_PACTADOS P, ALM_MATERIAS_PRIMAS M
        WHERE   P.MATERIA_PRIMA_ID = M.MATERIA_PRIMA_ID AND 
                VIGENTE = 1 AND P.PROVEEDOR_ID = pc_prov_id;
BEGIN
    dbms_output.put_line('Proveedores que ofrecen descuento mayor a ' || p_porcentaje || '%');
    dbms_output.put_line('==================================================================');
    FOR r1 IN c_prov LOOP
        dbms_output.put_line('Proveedor: ' || r1.RAZON_SOCIAL);
        dbms_output.put_line('Descuento ofrecido:  ' || r1.DESC_VOLUMEN_PCT || '%');
        dbms_output.put_line('    Listado de precios vigentes:');
        FOR r2 IN c_lista(r1.PROVEEDOR_ID) LOOP
            dbms_output.put_line('       - ' || RPAD(r2.DESCRIPCION, 35) || 'S/. ' ||LPAD(r2.PRECIO_UNITARIO, 6));
        END LOOP;
        dbms_output.put_line('------------------------------------------------------------------');
    END LOOP;
END PRC_REPORTE_PROVEEDORES;
/

exec PRC_REPORTE_PROVEEDORES( 4 );






