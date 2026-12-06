BEGIN;

WITH input AS (
    SELECT *
    FROM (
        VALUES (
            200006,
            1,
            'VEHICLE_STATUS',
            101,
            'Pass',
            'Synthetic vehicle status checked'
        )
    ) AS v(verification_id, application_id, check_code,
           registrar_id, result, reason)
),
locked_application AS (
    SELECT a.*
    FROM application AS a
    JOIN input AS p
      ON p.application_id = a.application_id
    FOR UPDATE OF a
)
INSERT INTO verification
    (verification_id, application_id, check_type_id,
     registrar_id, person_id, document_id,
     checked_at, result, reason)
SELECT p.verification_id,
       a.application_id,
       c.check_type_id,
       p.registrar_id,
       NULL,
       NULL,
       CURRENT_TIMESTAMP,
       p.result,
       p.reason
FROM locked_application AS a
CROSS JOIN input AS p
JOIN vehicle AS v
  ON v.vehicle_id = a.vehicle_id
JOIN checktype AS c
  ON c.code = p.check_code
 AND c.subject = 'VEHICLE'
WHERE a.status IN ('Submitted', 'Needs_info')
  AND c.code IN ('VEHICLE_STATUS', 'CURRENT_OWNER')
RETURNING *;

COMMIT;