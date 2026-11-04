--PREGUNTA 1

CREATE OR REPLACE FUNCTION FN_STOCK_DISPONIBLE (p_codigo VARCHAR2)
RETURN NUMBER
IS
    v_stock     ALM_MATERIAS_PRIMAS.STOCK_ACTUAL%type;
    v_activo    ALM_MATERIAS_PRIMAS.ACTIVO%type;
    v_n         NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO    v_n
    FROM ALM_MATERIAS_PRIMAS
    WHERE CODIGO=p_codigo;
    
    IF (v_n=0) THEN
        RETURN -1;
    END IF;
        
    SELECT STOCK_ACTUAL, ACTIVO
    INTO    v_stock, v_activo
    FROM ALM_MATERIAS_PRIMAS
    WHERE CODIGO=p_codigo;
    
    IF (v_activo=0) THEN
        RETURN -2;
    ELSE 
        RETURN v_stock;
    END IF;
    
END FN_STOCK_DISPONIBLE;
/

--PREGUNTA 2

SET SERVEROUTPUT ON;
DECLARE
    v_stock1  ALM_MATERIAS_PRIMAS.STOCK_ACTUAL%type;
    v_stock2  ALM_MATERIAS_PRIMAS.STOCK_ACTUAL%type;
BEGIN 
    v_stock1 := FN_STOCK_DISPONIBLE('MP-001');
    
    IF (v_stock1<0) THEN
        DBMS_OUTPUT.PUT_LINE('La materia prima con código MP-001 no existe');
    ELSE 
        DBMS_OUTPUT.PUT_LINE('Stock disponible de MP-001: ' || v_stock1);
    END IF;
    
    v_stock2 := FN_STOCK_DISPONIBLE('CAJ-ADU-001');
    
    IF (v_stock2<0) THEN
        DBMS_OUTPUT.PUT_LINE('La materia prima con código CAJ-ADU-001 no existe');
    ELSE 
        DBMS_OUTPUT.PUT_LINE('Stock disponible de CAJ-ADU-001: ' || v_stock2);
    END IF;
    
END;
/

--PREGUNTA 3

CREATE OR REPLACE FUNCTION FN_TOTAL_VENTAS (p_ejecutivo_id NUMBER)
RETURN NUMBER
IS
    v_total NUMBER;
BEGIN
    SELECT  NVL(SUM(D.CANTIDAD_PARES*M.PRECIO_MAYOR), 0)
    INTO    v_total
    FROM    COM_PEDIDOS P, COM_DETALLES_PEDIDOS D, CAT_MODELOS M, COM_CLIENTES C
    WHERE   P.PEDIDO_ID=D.PEDIDO_ID AND D.MODELO_ID=M.MODELO_ID AND
            C.CLIENTE_ID=P.CLIENTE_ID AND C.EJECUTIVO_ID=p_ejecutivo_id AND
            P.ESTADO='COMPLETADO';
    RETURN v_total;
END FN_TOTAL_VENTAS;
/

CREATE OR REPLACE FUNCTION FN_CATEGORIA_EJECUTIVO (p_ejecutivo_id NUMBER)
RETURN VARCHAR2
IS
    v_monto CAT_MODELOS.PRECIO_MAYOR%type;
BEGIN
    v_monto := FN_TOTAL_VENTAS(p_ejecutivo_id);
    
    IF  v_monto>=100000 THEN
        RETURN 'A';
    ELSIF v_monto>=50000 THEN
        RETURN 'B';
    ELSIF v_monto>=10000 THEN
        RETURN 'C';
    ELSE 
        RETURN 'D';
    END IF; 
            
END FN_CATEGORIA_EJECUTIVO;
/

--PREGUNTA 4

SET SERVEROUTPUT ON;
DECLARE
    v_venta             NUMBER;
    v_categoria         VARCHAR2(1);
    v_nombre_completo   VARCHAR2(120);
    c_ejecutivo_id      CONSTANT NUMBER := 3;
BEGIN 
    v_venta := FN_TOTAL_VENTAS(c_ejecutivo_id);
    v_categoria := FN_CATEGORIA_EJECUTIVO(c_ejecutivo_id);
    
    SELECT  NOMBRES || ' ' || APELLIDOS
    INTO    v_nombre_completo
    FROM    COM_EJECUTIVOS
    WHERE   EJECUTIVO_ID=c_ejecutivo_id;
    
    
    DBMS_OUTPUT.PUT_LINE('Ejecutivo: ' || v_nombre_completo || ' | Ventas: s/ ' || v_venta || ' | Categoria: ' || v_categoria);
END;
/        

--PREGUNTA 5

CREATE OR REPLACE FUNCTION FN_COSTO_FICHA_VIGENTE (p_modelo_id NUMBER, p_talla VARCHAR2)
RETURN NUMBER
IS
    v_costo     NUMBER;
    v_n_modelo  NUMBER;
    v_n_ficha   NUMBER;
    v_n_talla   NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO v_n_modelo
    FROM CAT_MODELOS
    WHERE MODELO_ID=p_modelo_id;
    
    IF v_n_modelo=0 THEN
        RETURN -1;
    END IF;
    
    SELECT  COUNT(*)
    INTO    v_n_ficha
    FROM    CAT_FICHAS_TECNICAS
    WHERE   MODELO_ID=p_modelo_id AND
            VIGENTE = 1;
            
    IF v_n_ficha=0 THEN
        RETURN -2;
    END IF;
    
    SELECT      COUNT(*)
    INTO        v_n_talla
    FROM        CAT_FICHAS_TECNICAS F, CAT_DETALLES_FICHAS D
    WHERE       F.FICHA_ID = D.FICHA_ID AND F.MODELO_ID=p_modelo_id AND
                F.VIGENTE = 1 AND D.TALLA = p_talla;
                
    IF v_n_talla=0 THEN
        RETURN -3;
    END IF;
    
    SELECT  ROUND(NVL(SUM(D.CANTIDAD_POR_PAR*M.COSTO_UNIT_PROMEDIO), 0), 2)
    INTO    v_costo
    FROM    CAT_DETALLES_FICHAS D, ALM_MATERIAS_PRIMAS M, CAT_FICHAS_TECNICAS F
    WHERE   M.MATERIA_PRIMA_ID = D.MATERIA_PRIMA_ID AND F.FICHA_ID = D.FICHA_ID AND
            F.VIGENTE = 1 AND F.MODELO_ID = p_modelo_id AND D.TALLA = p_talla;
    
    RETURN v_costo;
    
END FN_COSTO_FICHA_VIGENTE;
/

--PREGUNTA 6
SET SERVEROUTPUT ON;
DECLARE
    v_costo1        NUMBER;
    v_costo2        NUMBER;
    v_modeloID1     CONSTANT NUMBER:=307;
    v_talla1        CONSTANT VARCHAR2(3):='30';
    v_modeloID2     CONSTANT NUMBER:=999;
    v_talla2        CONSTANT VARCHAR2(3):='40';
BEGIN
    v_costo1 := FN_COSTO_FICHA_VIGENTE(v_modeloID1, v_talla1);
    v_costo2 := FN_COSTO_FICHA_VIGENTE(v_modeloID2, v_talla2);
        
    IF  v_costo1=-1  THEN
        DBMS_OUTPUT.PUT_LINE('El modelo ' || v_modeloID1 || ' no existe.');
    ELSIF  v_costo1=-2  THEN
        DBMS_OUTPUT.PUT_LINE('El modelo ' || v_modeloID1 || ' no tiene ficha técnica marcada como vigente.');
    ELSIF  v_costo1=-3  THEN
        DBMS_OUTPUT.PUT_LINE('El modelo ' || v_modeloID1 || ' tiene ficha vigente que no contempla la talla solicitada.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Costo de materiales por par del modelo ' || v_modeloID1 || ' talla ' || v_talla1 || ': S/ ' || v_costo1);
    END IF;

    IF  v_costo2=-1  THEN
        DBMS_OUTPUT.PUT_LINE('El modelo ' || v_modeloID2 || ' no existe.');
    ELSIF  v_costo2=-2  THEN
        DBMS_OUTPUT.PUT_LINE('El modelo ' || v_modeloID2 || ' no tiene ficha técnica marcada como vigente.');
    ELSIF  v_costo2=-3  THEN
        DBMS_OUTPUT.PUT_LINE('El modelo ' || v_modeloID2 || ' tiene ficha vigente que no contempla la talla solicitada.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Costo de materiales por par del modelo ' || v_modeloID2 || ' talla ' || v_talla2 || ': S/ ' || v_costo2);
    END IF;
END;
/
    
            
