-- Pregunta 1

CREATE OR REPLACE TRIGGER TR_BOOKING_AUDIT
BEFORE UPDATE ON EX261_BOOKINGS
FOR EACH ROW
BEGIN
    :NEW.UPDATED_AT := SYSTIMESTAMP;
    :NEW.UPDATED_BY := USER;
END TR_BOOKING_AUDIT;
/

CREATE OR REPLACE TRIGGER  TR_VALIDTE_BOOKING
BEFORE INSERT ON EX261_BOOKINGS
FOR EACH ROW
DECLARE 
    v_n     NUMBER;
BEGIN
    
    IF :NEW.CHECK_IN>=:NEW.CHECK_OUT THEN
        RAISE_APPLICATION_ERROR(-20000, 'Fechas no válidas');
    END IF;
    
    SELECT COUNT(*)
    INTO    v_n
    FROM EX261_BOOKINGS
    WHERE ROOM_ID = :NEW.ROOM_ID AND
          CHECK_IN < :NEW.CHECK_OUT AND 
          CHECK_OUT > :NEW.CHECK_IN AND
          BOOKING_STATUS <> 'Cancelled';
    
    IF v_n > 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Habitación ya se encuentra reservada para las fechas seleccionadas');
    END IF;
END TR_VALIDTE_BOOKING;
/

INSERT INTO ex261_bookings (booking_id, GUEST_ID, ROOM_ID, CHECK_IN, CHECK_OUT,
TOTAL_AMOUNT, BOOKING_STATUS, CREATED_AT, CREATED_BY)
VALUES
(13,10,10, TO_DATE('07/09/2026','DD/MM/YYYY'), TO_DATE('08/09/2026','DD/MM/YYYY'),
500,'Pending', SYSTIMESTAMP, USER);

INSERT INTO ex261_bookings (booking_id, GUEST_ID, ROOM_ID, CHECK_IN, CHECK_OUT,
TOTAL_AMOUNT, BOOKING_STATUS, CREATED_AT, CREATED_BY)
VALUES
(14,7,4, TO_DATE('15/07/2026','DD/MM/YYYY'), TO_DATE('17/07/2026','DD/MM/YYYY'),
550,'Pending', SYSTIMESTAMP, USER);
/

CREATE OR REPLACE TRIGGER TR_VALIDATE_PAYMENT
BEFORE INSERT ON ex261_FINANCIAL_TRANSACTIONS
FOR EACH ROW
DECLARE
    v_suma          NUMBER;
    v_total_amount  NUMBER;
BEGIN
    IF :NEW.TRANSACTION_TYPE_ID = 1 THEN
        SELECT NVL(SUM(AMOUNT), 0)
        INTO    v_suma
        FROM    EX261_FINANCIAL_TRANSACTIONS
        WHERE   BOOKING_ID = :NEW.BOOKING_ID AND
                TRANSACTION_TYPE_ID = 1;
        
        SELECT  TOTAL_AMOUNT
        INTO    v_total_amount
        FROM    EX261_BOOKINGS
        WHERE   BOOKING_ID = :NEW.BOOKING_ID;
        
        IF v_suma + :NEW.AMOUNT > v_total_amount THEN
            RAISE_APPLICATION_ERROR(-20002, 'El pago supera el total de la reserva');
        END IF;
    END IF;
END TR_VALIDATE_PAYMENT;
/

INSERT INTO ex261_BOOKINGS
(booking_id, guest_id, room_id, check_in, check_out, total_amount, booking_status)
VALUES
(100, 1, 1, TO_DATE('01/08/2026','DD/MM/YYYY'), TO_DATE('05/08/2026','DD/MM/YYYY'),
1000,'Confirmed');

INSERT INTO ex261_FINANCIAL_TRANSACTIONS
(transaction_id, booking_id, transaction_type_id, payment_method_id, amount, description)
VALUES
(100, 100, 1, 1, 400, 'Primer pago');

INSERT INTO ex261_FINANCIAL_TRANSACTIONS
(transaction_id, booking_id, transaction_type_id, payment_method_id, amount, description)
VALUES
(101, 100, 1, 1, 600, 'Pago final');

INSERT INTO ex261_FINANCIAL_TRANSACTIONS
(transaction_id, booking_id, transaction_type_id, payment_method_id, amount,
description)
VALUES
(102, 100, 1, 1, 100,'Pago adicional');


