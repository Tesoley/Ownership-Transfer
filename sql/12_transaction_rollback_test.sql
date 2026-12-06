-- КРОК 1. Виконання до цього SELECT включно.
-- Очікуємо: заява створена всередині транзакції.

BEGIN;

INSERT INTO vehicle
    (vehicle_id, vin, make, model, year)
VALUES
    (299901, 'TEST0000000299901', 'Test', 'Rollback', 2020);

INSERT INTO application
    (application_id, number, vehicle_id,
     application_type, created_by, status, created_at)
VALUES
    (299901, 'TEST-ROLLBACK-299901', 299901,
     'Sale', 101, 'Submitted', CURRENT_TIMESTAMP);

SELECT application_id, status
FROM application
WHERE application_id = 299901;


-- КРОК 2. Окреме виконання.
-- Очікуємо помилку sale_participants_check:
-- продавець і покупець однакові.

INSERT INTO saleapplication
    (application_id, seller_id, buyer_id)
VALUES
    (299901, 1, 1);


-- КРОК 3. Після помилки.

ROLLBACK;


-- КРОК 4. Виконання після ROLLBACK.
-- Очікуємо 0 в усіх трьох рядках.

SELECT 'vehicle' AS table_name, COUNT(*) AS remaining_rows
FROM vehicle
WHERE vehicle_id = 299901

UNION ALL

SELECT 'application', COUNT(*)
FROM application
WHERE application_id = 299901

UNION ALL

SELECT 'saleapplication', COUNT(*)
FROM saleapplication
WHERE application_id = 299901;