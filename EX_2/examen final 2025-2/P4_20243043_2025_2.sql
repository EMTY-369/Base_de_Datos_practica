-- PREGUNTA 4
-- P4a

CREATE OR REPLACE TRIGGER VERIFICA_Y_CALCULA
BEFORE INSERT ON ex2_movimiento
FOR EACH ROW
DECLARE
    v_factor_venta    NUMBER;
    v_factor_compra   NUMBER;
    v_saldo           NUMBER;
    v_id_moneda       CHAR(1 byte);
BEGIN
    SELECT  cambioventa, cambiocompra  INTO   v_factor_venta, v_factor_compra
    FROM    ex2_tipocambio
    WHERE   TO_CHAR(FECHA, 'YYYY-MM-DD') = '2025-12-02';
    
    SELECT  IDMONEDA, SALDO INTO    v_id_moneda, v_saldo
    FROM    EX2_CUENTA
    WHERE   IDCUENTA = :NEW.IDCUENTA;
    
    IF :NEW.MONTOSOLES=0 THEN
        :NEW.MONTOSOLES := ROUND(:NEW.MONTODOLARES* CASE :NEW.IDTIPOMOVIMIENTO
                                                         WHEN  'R' THEN v_factor_venta
                                                         ELSE v_factor_compra
                                                         END, 2);
    ELSE
        :NEW.MONTODOLARES := ROUND(:NEW.MONTOSOLES/ CASE :NEW.IDTIPOMOVIMIENTO
                                                         WHEN  'D' THEN v_factor_venta
                                                         ELSE v_factor_compra
                                                         END, 2);
    END IF;
    
    IF :NEW.IDTIPOMOVIMIENTO = 'R' THEN
        IF v_saldo < CASE v_id_moneda   
                            WHEN    'S'  THEN   :NEW.MONTOSOLES
                            ELSE    :NEW.MONTODOLARES
                            END THEN
            RAISE_APPLICATION_ERROR(-20101, 'SIN SALDO SUFICIENTE');            
        END IF;
    END IF;
END VERIFICA_Y_CALCULA;
/

--P4b


CREATE OR REPLACE TRIGGER ACTUALIZA_SALDO
AFTER INSERT ON ex2_movimiento
FOR EACH ROW
DECLARE
    v_id_moneda       CHAR(1 byte);
BEGIN
    SELECT  IDMONEDA    INTO    v_id_moneda
    FROM    ex2_cuenta
    WHERE   IDCUENTA = :NEW.IDCUENTA;
    
    IF  :NEW.IDTIPOMOVIMIENTO = 'D' THEN
        UPDATE  EX2_CUENTA
        SET     SALDO = SALDO + CASE v_id_moneda
                                WHEN  'S' THEN  :NEW.MONTOSOLES
                                ELSE    :NEW.MONTODOLARES
                                END
        WHERE   IDCUENTA = :NEW.IDCUENTA;
    ELSE 
        UPDATE  EX2_CUENTA
        SET     SALDO = SALDO - CASE v_id_moneda
                                WHEN  'S' THEN  :NEW.MONTOSOLES
                                ELSE    :NEW.MONTODOLARES
                                END
        WHERE   IDCUENTA = :NEW.IDCUENTA;
    END IF;
END ACTUALIZA_SALDO;
/



SELECT  M.idtipomovimiento, M.montosoles, M.montodolares, C.IDCUENTA, C.saldo
FROM    ex2_movimiento M, ex2_cuenta C
WHERE   M.IDCUENTA = C.IDCUENTA;