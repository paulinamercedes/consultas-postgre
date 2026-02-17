--creacion de las tablas 

CREATE TABLE usuario (
id SERIAL PRIMARY KEY,
nombre VARCHAR(50),
apellido VARCHAR(50),
email VARCHAR(50) UNIQUE 
);


CREATE TABLE cuenta (
id SERIAL PRIMARY KEY, 
usuarios_id INTEGER REFERENCES usuarios(id),
monto NUMERIC(10,2) CHECK (monto >= 0)
);


-- insertar los datos 

BEGIN;

UPDATE cuenta
SET monto = monto - 200
WHERE usuario_id = 1;

UPDATE cuenta                        
SET monto = monto + 200
WHERE usuario_id = 2;

COMMIT;

-- concurrencia 
--VENTANA 1 
BEGIN;

SELECT * FROM cuenta 
WHERE usuario_id = 1
FOR UPDATE;

UPDATE cuenta 
SET monto = monto - 100
WHERE usuario_id = 1;

--finalizacion de la primera transaccion
COMMIT;

--VENTANA 2 
BEGIN; 
UPDATE cuenta 
SET monto = monto - 50
WHERE usuario_id = 1; 

--ROLLBACK 
DO $$ 
DECLARE
    saldo_actual NUMERIC;
BEGIN
    SELECT monto INTO saldo_actual
    FROM cuenta
    WHERE usuario_id = 1
    FOR UPDATE;

    IF saldo_actual < 1000 THEN
        RAISE EXCEPTION 'Saldo insuficiente para realizar la transferencia';
    END IF;

    UPDATE cuenta
    SET monto = monto - 1000
    WHERE usuario_id = 1;

    UPDATE cuenta
    SET monto = monto + 1000
    WHERE usuario_id = 2;

END $$;