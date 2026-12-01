-- ==========================================================
-- HOTEL RESERVATION SYSTEM
-- Oracle Database 12c
-- ==========================================================

-- =========================
-- ROOM_TYPES
-- =========================
CREATE TABLE ex261_ROOM_TYPES (
    room_type_id NUMBER CONSTRAINT PK_ROOM_TYPES PRIMARY KEY,
    room_type_name VARCHAR2(50) NOT NULL,
    description VARCHAR2(200),
    CONSTRAINT UK_ROOM_TYPES_NAME UNIQUE (room_type_name)
);

-- =========================
-- ROOMS
-- =========================
CREATE TABLE ex261_ROOMS (
    room_id NUMBER CONSTRAINT PK_ROOMS PRIMARY KEY,
    room_number VARCHAR2(10) NOT NULL,
    room_type_id NUMBER NOT NULL,
    price NUMBER(10,2) NOT NULL,
    CONSTRAINT UK_ROOMS_NUMBER UNIQUE(room_number),
    CONSTRAINT CK_ROOMS_PRICE CHECK(price>0),
    CONSTRAINT FK_ROOMS_ROOMTYPE
        FOREIGN KEY(room_type_id)
        REFERENCES ex261_ROOM_TYPES(room_type_id)
);

-- =========================
-- GUESTS
-- =========================
CREATE TABLE ex261_GUESTS (
    guest_id NUMBER CONSTRAINT PK_GUESTS PRIMARY KEY,
    first_name VARCHAR2(40) NOT NULL,
    last_name VARCHAR2(40) NOT NULL,
    document_number VARCHAR2(20) NOT NULL,
    email VARCHAR2(100),
    phone VARCHAR2(20),
    join_date DATE DEFAULT SYSDATE NOT NULL,
    CONSTRAINT UK_GUEST_DOCUMENT UNIQUE(document_number),
    CONSTRAINT UK_GUEST_EMAIL UNIQUE(email)
);

-- =========================
-- STAFF
-- =========================
CREATE TABLE ex261_STAFF (
    staff_id NUMBER CONSTRAINT PK_STAFF PRIMARY KEY,
    first_name VARCHAR2(40) NOT NULL,
    last_name VARCHAR2(40) NOT NULL,
    role VARCHAR2(50) NOT NULL,
    hire_date DATE DEFAULT SYSDATE,
    email VARCHAR2(100),
    CONSTRAINT UK_STAFF_EMAIL UNIQUE(email)
);

-- =========================
-- PAYMENT METHODS
-- =========================
CREATE TABLE ex261_PAYMENT_METHODS (
    payment_method_id NUMBER CONSTRAINT PK_PAYMENT_METHODS PRIMARY KEY,
    payment_method_name VARCHAR2(30) NOT NULL,
    description VARCHAR2(200),
    CONSTRAINT UK_PAYMENT_METHOD UNIQUE(payment_method_name)
);

-- =========================
-- TRANSACTION TYPES
-- =========================
CREATE TABLE ex261_TRANSACTION_TYPES (
    transaction_type_id NUMBER CONSTRAINT PK_TRANSACTION_TYPES PRIMARY KEY,
    transaction_type_name VARCHAR2(30) NOT NULL,
    description VARCHAR2(200),
    CONSTRAINT UK_TRANSACTION_TYPE UNIQUE(transaction_type_name)
);

-- =========================
-- BOOKINGS
-- =========================
CREATE TABLE ex261_BOOKINGS (
    booking_id NUMBER CONSTRAINT PK_BOOKINGS PRIMARY KEY,
    guest_id NUMBER NOT NULL,
    room_id NUMBER NOT NULL,
    check_in DATE NOT NULL,
    check_out DATE NOT NULL,
    total_amount NUMBER(10,2) NOT NULL,
    booking_status VARCHAR2(20) DEFAULT 'Confirmed' NOT NULL,
    remarks VARCHAR2(300),
    created_at TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    created_by VARCHAR2(30) DEFAULT USER NOT NULL,
    updated_at TIMESTAMP,
    updated_by VARCHAR2(30),
    cancelled_at TIMESTAMP,
    CONSTRAINT FK_BOOKING_GUEST
        FOREIGN KEY(guest_id) REFERENCES ex261_GUESTS(guest_id),
    CONSTRAINT FK_BOOKING_ROOM
        FOREIGN KEY(room_id) REFERENCES ex261_ROOMS(room_id),
    CONSTRAINT CK_BOOKING_DATES
        CHECK(check_out > check_in),
    CONSTRAINT CK_BOOKING_AMOUNT
        CHECK(total_amount >= 0),
    CONSTRAINT CK_BOOKING_STATUS
        CHECK(booking_status IN
        ('Pending','Confirmed','CheckedIn','CheckedOut','Cancelled','NoShow'))
);

-- =========================
-- BOOKING STATUS HISTORY
-- =========================
CREATE TABLE ex261_BOOKING_STATUS_HISTORY (
    history_id NUMBER CONSTRAINT PK_BOOKING_HISTORY PRIMARY KEY,
    booking_id NUMBER NOT NULL,
    old_status VARCHAR2(20) NOT NULL,
    new_status VARCHAR2(20) NOT NULL,
    change_date TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    changed_by VARCHAR2(30) DEFAULT USER NOT NULL,
    comments VARCHAR2(300),
    CONSTRAINT FK_HISTORY_BOOKING
        FOREIGN KEY(booking_id)
        REFERENCES ex261_BOOKINGS(booking_id),
    CONSTRAINT CK_HISTORY_OLD
        CHECK(old_status IN
        ('Pending','Confirmed','CheckedIn','CheckedOut','Cancelled','NoShow')),
    CONSTRAINT CK_HISTORY_NEW
        CHECK(new_status IN
        ('Pending','Confirmed','CheckedIn','CheckedOut','Cancelled','NoShow'))
);

-- =========================
-- FINANCIAL TRANSACTIONS
-- =========================
CREATE TABLE ex261_FINANCIAL_TRANSACTIONS (
    transaction_id NUMBER CONSTRAINT PK_FINANCIAL_TRANSACTIONS PRIMARY KEY,
    booking_id NUMBER NOT NULL,
    transaction_type_id NUMBER NOT NULL,
    payment_method_id NUMBER,
    amount NUMBER(10,2) NOT NULL,
    transaction_date TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    description VARCHAR2(300),
    created_by VARCHAR2(30) DEFAULT USER NOT NULL,
    CONSTRAINT FK_FIN_BOOKING
        FOREIGN KEY(booking_id)
        REFERENCES ex261_BOOKINGS(booking_id),
    CONSTRAINT FK_FIN_TYPE
        FOREIGN KEY(transaction_type_id)
        REFERENCES ex261_TRANSACTION_TYPES(transaction_type_id),
    CONSTRAINT FK_FIN_METHOD
        FOREIGN KEY(payment_method_id)
        REFERENCES ex261_PAYMENT_METHODS(payment_method_id),
    CONSTRAINT CK_FIN_AMOUNT CHECK(amount>0)
);

-- =========================
-- INDEXES
-- =========================
CREATE INDEX IDX_BOOKINGS_ROOM_DATES
ON ex261_BOOKINGS(room_id,check_in,check_out);

CREATE INDEX IDX_BOOKINGS_GUEST
ON ex261_BOOKINGS(guest_id);

CREATE INDEX IDX_FINANCIAL_BOOKING
ON ex261_FINANCIAL_TRANSACTIONS(booking_id);

CREATE INDEX IDX_HISTORY_BOOKING
ON ex261_BOOKING_STATUS_HISTORY(booking_id);

-- =========================
-- INITIAL CATALOG DATA
-- =========================
INSERT INTO ex261_ROOM_TYPES(room_type_id,room_type_name,description) VALUES(1,'Single','Single room');
INSERT INTO ex261_ROOM_TYPES(room_type_id,room_type_name,description) VALUES(2,'Double','Double room');
INSERT INTO ex261_ROOM_TYPES(room_type_id,room_type_name,description) VALUES(3,'Family','Family room');
INSERT INTO ex261_ROOM_TYPES(room_type_id,room_type_name,description) VALUES(4,'Suite','Suite');
INSERT INTO ex261_ROOM_TYPES(room_type_id,room_type_name,description) VALUES(5,'Suite Deluxe','Luxury suite');

INSERT INTO ex261_PAYMENT_METHODS(payment_method_id,payment_method_name,description) VALUES(1,'Cash','Cash payment');
INSERT INTO ex261_PAYMENT_METHODS(payment_method_id,payment_method_name,description) VALUES(2,'Credit Card','Credit card');
INSERT INTO ex261_PAYMENT_METHODS(payment_method_id,payment_method_name,description) VALUES(3,'Debit Card','Debit card');
INSERT INTO ex261_PAYMENT_METHODS(payment_method_id,payment_method_name,description) VALUES(4,'Bank Transfer','Bank transfer');
INSERT INTO ex261_PAYMENT_METHODS(payment_method_id,payment_method_name,description) VALUES(5,'Digital Wallet','Digital wallet');

INSERT INTO ex261_TRANSACTION_TYPES(transaction_type_id,transaction_type_name,description) VALUES(1,'PAYMENT','Customer payment');
INSERT INTO ex261_TRANSACTION_TYPES(transaction_type_id,transaction_type_name,description) VALUES(2,'REFUND','Refund');
INSERT INTO ex261_TRANSACTION_TYPES(transaction_type_id,transaction_type_name,description) VALUES(3,'PENALTY','Cancellation penalty');
INSERT INTO ex261_TRANSACTION_TYPES(transaction_type_id,transaction_type_name,description) VALUES(4,'DISCOUNT','Commercial discount');
INSERT INTO ex261_TRANSACTION_TYPES(transaction_type_id,transaction_type_name,description) VALUES(5,'ADJUSTMENT','Accounting adjustment');

COMMIT;
