BEGIN;

WITH input AS (
    SELECT *
    FROM (
        VALUES (
            200004,
            1,
            101,
            2,
            'Pass',
            'Synthetic buyer identity checked'
        )
    ) AS v(verification_id, application_id,
           registrar_id, person_id, result, reason)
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
       p.person_id,
       NULL,
       CURRENT_TIMESTAMP,
       p.result,
       p.reason
FROM locked_application AS a
CROSS JOIN input AS p
JOIN checktype AS c
  ON c.code = 'PERSON_IDENTITY'
 AND c.subject = 'PERSON'
LEFT JOIN saleapplication AS s
  ON s.application_id = a.application_id
LEFT JOIN inheritanceapplication AS i
  ON i.application_id = a.application_id
WHERE a.status IN ('Submitted', 'Needs_info')
  AND (
      (a.application_type = 'Sale'
       AND p.person_id IN (s.seller_id, s.buyer_id))
      OR
      (a.application_type = 'Inheritance'
       AND p.person_id = i.heir_id)
  )
RETURNING *;

COMMIT;