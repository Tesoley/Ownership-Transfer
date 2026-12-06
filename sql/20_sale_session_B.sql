-- КРОК B1: виконати після A1.
-- SELECT чекатиме, поки А завершить транзакцію.

BEGIN ISOLATION LEVEL READ COMMITTED;

SELECT vehicle_id
FROM vehicle
WHERE vehicle_id = 6
FOR UPDATE;


-- КРОК B2: виконати після завершення А.
-- Після ROLLBACK А очікуємо 11.
-- Після COMMIT А очікуємо 12.

SELECT person_id AS current_owner
FROM ownership
WHERE vehicle_id = 6
  AND valid_to IS NULL;


-- КРОК B3: спробувати створити продаж від 12 до 2.
-- Після ROLLBACK А очікуємо 0 рядків.
-- Після COMMIT А очікуємо рядок 290005, 12, 2.

WITH created_application AS (
    INSERT INTO application
        (application_id, number, vehicle_id,
         application_type, created_by, status, created_at)
    SELECT 290005,
           'TEST-INHERITED-SALE-290005',
           6,
           'Sale',
           101,
           'Submitted',
           CURRENT_TIMESTAMP
    WHERE EXISTS (
        SELECT 1
        FROM ownership
        WHERE vehicle_id = 6
          AND person_id = 12
          AND valid_to IS NULL
    )
    RETURNING application_id
)
INSERT INTO saleapplication
    (application_id, seller_id, buyer_id)
SELECT application_id, 12, 2
FROM created_application
RETURNING *;


-- КРОК B4: завершити транзакцію Б.

COMMIT;


-- КРОК B5: перевірити збережену заяву.
-- Після тесту з ROLLBACK А: 0 рядків.
-- Після тесту з COMMIT А: 290005, Submitted, 12, 2, 12.

SELECT a.application_id,
       a.status,
       s.seller_id,
       s.buyer_id,
       o.person_id AS current_owner
FROM application AS a
JOIN saleapplication AS s
  ON s.application_id = a.application_id
JOIN ownership AS o
  ON o.vehicle_id = a.vehicle_id
 AND o.valid_to IS NULL
WHERE a.application_id = 290005;