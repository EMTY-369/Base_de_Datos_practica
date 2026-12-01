----------------------------------------------------
-- OPCIONAL: LIMPIAR DATOS ANTERIORES
----------------------------------------------------
DELETE FROM ex2_movimiento;
DELETE FROM ex2_tipocambio;
DELETE FROM ex2_cuenta;
DELETE FROM ex2_tipomovimiento;
DELETE FROM ex2_moneda;

----------------------------------------------------
-- TABLA: ex2_moneda  (solo SOLES y DOLARES)
----------------------------------------------------
INSERT INTO ex2_moneda (idmoneda, dmoneda) VALUES ('S', 'SOLES');
INSERT INTO ex2_moneda (idmoneda, dmoneda) VALUES ('D', 'DOLARES');

----------------------------------------------------
-- TABLA: ex2_tipomovimiento (solo DEPOSITO y RETIRO)
----------------------------------------------------
INSERT INTO ex2_tipomovimiento (idtipomovimiento, dtipomovimiento)
VALUES ('D', 'DEPOSITO');

INSERT INTO ex2_tipomovimiento (idtipomovimiento, dtipomovimiento)
VALUES ('R', 'RETIRO');

----------------------------------------------------
-- TABLA: ex2_cuenta (5 cuentas en soles y dólares)
----------------------------------------------------
INSERT INTO ex2_cuenta (idcuenta, idmoneda, saldo)
VALUES ('0000000001', 'S', 1500);   -- cuenta en soles

INSERT INTO ex2_cuenta (idcuenta, idmoneda, saldo)
VALUES ('0000000002', 'D',  800);   -- cuenta en dólares

INSERT INTO ex2_cuenta (idcuenta, idmoneda, saldo)
VALUES ('0000000003', 'S', 2200);   -- cuenta en soles

INSERT INTO ex2_cuenta (idcuenta, idmoneda, saldo)
VALUES ('0000000004', 'D', 1200);   -- cuenta en dólares

INSERT INTO ex2_cuenta (idcuenta, idmoneda, saldo)
VALUES ('0000000005', 'S',  600);   -- cuenta en soles

----------------------------------------------------
-- TABLA: ex2_tipocambio (5 fechas de tipo de cambio)
----------------------------------------------------
INSERT INTO ex2_tipocambio (fecha, cambioventa, cambiocompra)
VALUES (TO_DATE('2025-11-27','YYYY-MM-DD'), 3.60, 3.55);

INSERT INTO ex2_tipocambio (fecha, cambioventa, cambiocompra)
VALUES (TO_DATE('2025-11-28','YYYY-MM-DD'), 3.62, 3.56);

INSERT INTO ex2_tipocambio (fecha, cambioventa, cambiocompra)
VALUES (TO_DATE('2025-11-29','YYYY-MM-DD'), 3.65, 3.58);

INSERT INTO ex2_tipocambio (fecha, cambioventa, cambiocompra)
VALUES (TO_DATE('2025-12-01','YYYY-MM-DD'), 3.67, 3.62);

INSERT INTO ex2_tipocambio (fecha, cambioventa, cambiocompra)
VALUES (TO_DATE('2025-12-02','YYYY-MM-DD'), 3.66, 3.59);

COMMIT;
----------------------------------------------------
-- TABLA: ex2_movimiento (solo DEPOSITO y RETIRO)
-- Ejecutar luego de implementar los TRIGGERS
----------------------------------------------------
-- Cuenta 0000000001 (SOLES)
INSERT INTO ex2_movimiento
(idmovimiento, idtipomovimiento, idcuenta, montosoles, montodolares, fecha)
VALUES (1, 'D', '0000000001', 400, 0, SYSDATE);   -- depósito en soles

INSERT INTO ex2_movimiento
(idmovimiento, idtipomovimiento, idcuenta, montosoles, montodolares, fecha)
VALUES (2, 'R', '0000000001', 150, 0, SYSDATE);   -- retiro en soles

-- Cuenta 0000000002 (DOLARES)
INSERT INTO ex2_movimiento
(idmovimiento, idtipomovimiento, idcuenta, montosoles, montodolares, fecha)
VALUES (3, 'D', '0000000002', 0, 100, SYSDATE);   -- depósito en dólares

INSERT INTO ex2_movimiento
(idmovimiento, idtipomovimiento, idcuenta, montosoles, montodolares, fecha)
VALUES (4, 'R', '0000000002', 0,  30, SYSDATE);   -- retiro en dólares

-- Cuenta 0000000003 (SOLES)
INSERT INTO ex2_movimiento
(idmovimiento, idtipomovimiento, idcuenta, montosoles, montodolares, fecha)
VALUES (5, 'D', '0000000003', 800, 0, SYSDATE);   -- depósito en soles

-- Cuenta 0000000004 (DOLARES)
INSERT INTO ex2_movimiento
(idmovimiento, idtipomovimiento, idcuenta, montosoles, montodolares, fecha)
VALUES (6, 'R', '0000000004', 0,  1300, SYSDATE);   -- depósito en dólares

-- Cuenta 0000000005 (SOLES)
INSERT INTO ex2_movimiento
(idmovimiento, idtipomovimiento, idcuenta, montosoles, montodolares, fecha)
VALUES (7, 'R', '0000000005',  50, 0, SYSDATE);   -- retiro en soles

-- Opcional
COMMIT;
