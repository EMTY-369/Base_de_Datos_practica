DROP TABLE EX2_TIPOCAMBIO;
DROP TABLE EX2_MOVIMIENTO;
DROP TABLE EX2_TIPOMOVIMIENTO;
DROP TABLE EX2_CUENTA;
DROP TABLE EX2_MONEDA;
/
/*SET dateformat dmy;*/
ALTER SESSION SET NLS_DATE_FORMAT = 'DD/MM/YYYY HH24:MI';
/
CREATE TABLE ex2_cuenta (
    idcuenta   CHAR(10) NOT NULL,
    idmoneda   CHAR(1) NOT NULL,
    saldo      NUMBER
);

ALTER TABLE ex2_cuenta ADD CONSTRAINT ex2_cuenta_pk PRIMARY KEY ( idcuenta );

CREATE TABLE ex2_moneda (
    idmoneda   CHAR(1) NOT NULL,
    dmoneda    CHAR(10) NOT NULL
);

ALTER TABLE ex2_moneda ADD CONSTRAINT ex2_moneda_pk PRIMARY KEY ( idmoneda );

CREATE TABLE ex2_movimiento (
    idmovimiento       NUMBER NOT NULL,
    idtipomovimiento   CHAR(1) NOT NULL,
    idcuenta           CHAR(10) NOT NULL,
    montosoles         NUMBER NOT NULL,
    montodolares       NUMBER NOT NULL,
    fecha	       DATE NOT NULL
);

ALTER TABLE ex2_movimiento ADD CONSTRAINT ex2_movimiento_pk PRIMARY KEY ( idmovimiento );

CREATE TABLE ex2_tipocambio (
    fecha          DATE NOT NULL,
    cambioventa    NUMBER NOT NULL,
    cambiocompra   NUMBER NOT NULL
);

ALTER TABLE ex2_tipocambio ADD CONSTRAINT ex2_tipocambio_pk PRIMARY KEY ( fecha );

CREATE TABLE ex2_tipomovimiento (
    idtipomovimiento   CHAR(1) NOT NULL,
    dtipomovimiento    CHAR(10) NOT NULL
);

ALTER TABLE ex2_tipomovimiento ADD CONSTRAINT ex2_tipomovimiento_pk PRIMARY KEY ( idtipomovimiento );

ALTER TABLE ex2_cuenta
    ADD CONSTRAINT cuenta_moneda_fk FOREIGN KEY ( idmoneda )
        REFERENCES ex2_moneda ( idmoneda );

ALTER TABLE ex2_movimiento
    ADD CONSTRAINT movimiento_cuenta_fk FOREIGN KEY ( idcuenta )
        REFERENCES ex2_cuenta ( idcuenta );

ALTER TABLE ex2_movimiento
    ADD CONSTRAINT movimiento_tipomovimiento_fk FOREIGN KEY ( idtipomovimiento )
        REFERENCES ex2_tipomovimiento ( idtipomovimiento );

