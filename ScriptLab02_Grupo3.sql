-- Nodo 1
SELECT tableoid::regclass as PARTICION, * FROM clientes;

CREATE TABLE clientes (
    clienteid     VARCHAR(10)   NOT NULL,
    nombre        VARCHAR(100)  NOT NULL,
    email         VARCHAR(150),
    provincia     VARCHAR(50)   NOT NULL,
    fecharegistro DATE          DEFAULT CURRENT_DATE,
    PRIMARY KEY (clienteid, provincia)
) PARTITION BY LIST (provincia);

--PARTICION PICHINCHA
CREATE TABLE clientes_pichincha
    PARTITION OF clientes
    FOR VALUES IN ('Pichincha');

--iNSERCION DE DATOS 
INSERT INTO clientes (clienteid, nombre, email, provincia, fecharegistro) VALUES
    ('C001', 'Ana Torres',  'ana@mail.com',   'Pichincha', '2024-01-10'),
    ('C003', 'Luis Mora',    'luis@mail.com',  'Pichincha', '2024-02-15'),
    ('C005', 'Jorge Pinto',  'jorge@mail.com', 'Pichincha', '2024-03-20');

-- Consulta directa a la partición hija:
SELECT * FROM clientes_pichincha;
-- Confirma la restricción de la partición:
SELECT conname, pg_get_constraintdef(oid)
FROM   pg_constraint
WHERE  conrelid = 'clientes_pichincha'::regclass;

-- Nodo 2
SELECT tableoid::regclass AS particion, * FROM clientes;

CREATE TABLE clientes (
    clienteid     VARCHAR(10)   NOT NULL,
    nombre        VARCHAR(100)  NOT NULL,
    email         VARCHAR(150),
    provincia     VARCHAR(50)   NOT NULL,
    fecharegistro DATE          DEFAULT CURRENT_DATE,
    PRIMARY KEY (clienteid, provincia)
) PARTITION BY LIST (provincia);

--PARTICION GUAYAS
CREATE TABLE clientes_guayas
    PARTITION OF clientes
    FOR VALUES IN ('Guayas');

--INSERCION DE DATOS
INSERT INTO clientes (clienteid, nombre, email, provincia, fecharegistro) VALUES
    ('C002', 'Pedro Vega',  'pedro@mail.com', 'Guayas', '2024-01-20'),
    ('C004', 'María León',  'maria@mail.com', 'Guayas', '2024-02-28');
-- Consulta directa a la partición hija:
SELECT * FROM clientes_guayas;

-- Confirma la restricción de la partición:
SELECT conname, pg_get_constraintdef(oid)
FROM   pg_constraint
WHERE  conrelid = 'clientes_guayas'::regclass;

-- Nodo 1
-- =======================================================
-- HITO A: FRAGMENTACIÓN PRIMARIA (CLIENTES - PICHINCHA)
-- =======================================================

-- 1. Crear la tabla maestra de clientes con particionamiento por lista
CREATE TABLE clientes (
    clienteid     VARCHAR(10)   NOT NULL,
    nombre        VARCHAR(100)  NOT NULL,
    email         VARCHAR(150),
    provincia     VARCHAR(50)   NOT NULL,
    fecharegistro DATE          DEFAULT CURRENT_DATE,
    PRIMARY KEY (clienteid, provincia)
) PARTITION BY LIST (provincia);

-- 2. Crear la partición física exclusiva para Pichincha
CREATE TABLE clientes_pichincha
    PARTITION OF clientes
    FOR VALUES IN ('Pichincha');

-- 3. Insertar los clientes correspondientes a Pichincha
INSERT INTO clientes (clienteid, nombre, email, provincia, fecharegistro) VALUES
    ('C001', 'Ana Torres',  'ana@mail.com',   'Pichincha', '2024-01-10'),
    ('C003', 'Luis Mora',    'luis@mail.com',  'Pichincha', '2024-02-15'),
    ('C005', 'Jorge Pinto',  'jorge@mail.com', 'Pichincha', '2024-03-20');


-- =======================================================
-- HITO B: FRAGMENTACIÓN DERIVADA (PEDIDOS - NODO 1)
-- =======================================================

-- 4. Crear la tabla maestra de pedidos particionada por ClienteID
CREATE TABLE pedidos (
    pedidoid    VARCHAR(10)   NOT NULL,
    clienteid   VARCHAR(10)   NOT NULL,
    fechapedido DATE          NOT NULL,
    monto       NUMERIC(10,2) NOT NULL,
    lugarorigen VARCHAR(50),
    PRIMARY KEY (pedidoid, clienteid)
) PARTITION BY LIST (clienteid);

-- 5. Crear la partición para los pedidos de los clientes locales (C001, C003, C005)
CREATE TABLE pedidos_clientes_pichincha
    PARTITION OF pedidos
    FOR VALUES IN ('C001', 'C003', 'C005');

-- 6. Insertar los pedidos correspondientes a los clientes de Pichincha
INSERT INTO pedidos (pedidoid, clienteid, fechapedido, monto, lugarorigen) VALUES
    ('P001', 'C001', '2024-01-15', 150.00, 'Pichincha'),
    ('P003', 'C003', '2024-02-20', 320.50, 'Guayas'),
    ('P005', 'C001', '2024-03-05', 45.00,  'Manabí');

-- 7. Verificación Local (Opcional)
SELECT tableoid::regclass AS particion, * FROM clientes;
SELECT tableoid::regclass AS particion, * FROM pedidos;

-- Nodo 2

-- =======================================================
-- HITO A: FRAGMENTACIÓN PRIMARIA (CLIENTES - GUAYAS)
-- =======================================================

-- 1. Crear la tabla maestra de clientes en el Nodo 2
CREATE TABLE clientes (
    clienteid     VARCHAR(10)   NOT NULL,
    nombre        VARCHAR(100)  NOT NULL,
    email         VARCHAR(150),
    provincia     VARCHAR(50)   NOT NULL,
    fecharegistro DATE          DEFAULT CURRENT_DATE,
    PRIMARY KEY (clienteid, provincia)
) PARTITION BY LIST (provincia);

-- 2. Crear la partición física exclusiva para Guayas
CREATE TABLE clientes_guayas
    PARTITION OF clientes
    FOR VALUES IN ('Guayas');

-- 3. Insertar los clientes correspondientes a Guayas
INSERT INTO clientes (clienteid, nombre, email, provincia, fecharegistro) VALUES
    ('C002', 'Pedro Vega',  'pedro@mail.com', 'Guayas', '2024-01-20'),
    ('C004', 'María León',  'maria@mail.com', 'Guayas', '2024-02-28');


-- =======================================================
-- HITO B: FRAGMENTACIÓN DERIVADA (PEDIDOS - NODO 2)
-- =======================================================

-- 4. Crear la tabla maestra de pedidos en el Nodo 2
CREATE TABLE pedidos (
    pedidoid    VARCHAR(10)   NOT NULL,
    clienteid   VARCHAR(10)   NOT NULL,
    fechapedido DATE          NOT NULL,
    monto       NUMERIC(10,2) NOT NULL,
    lugarorigen VARCHAR(50),
    PRIMARY KEY (pedidoid, clienteid)
) PARTITION BY LIST (clienteid);

-- 5. Crear la partición para los pedidos de los clientes locales (C002, C004)
CREATE TABLE pedidos_clientes_guayas
    PARTITION OF pedidos
    FOR VALUES IN ('C002', 'C004');

-- 6. Insertar los pedidos correspondientes a los clientes de Guayas
INSERT INTO pedidos (pedidoid, clienteid, fechapedido, monto, lugarorigen) VALUES
    ('P002', 'C002', '2024-01-22', 85.00,  'Guayas'),
    ('P004', 'C004', '2024-03-01', 120.00, 'Pichincha'),
    ('P006', 'C002', '2024-03-12', 210.00, 'Loja');

-- 7. Verificación Local (Opcional)
SELECT tableoid::regclass AS particion, * FROM clientes;
SELECT tableoid::regclass AS particion, * FROM pedidos;