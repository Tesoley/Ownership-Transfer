BEGIN;

WITH input AS (
    SELECT *
    FROM (
        VALUES (
            200002,
            1,
            6,
            101,
            200005,
            'Pass',
            'Synthetic payment receipt checked'
        )
    ) AS v(verification_id, application_id, check_type_id,
           registrar_id, document_id, result, reason)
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
       p.check_type_id,
       p.registrar_id,
       NULL,
       d.document_id,
       CURRENT_TIMESTAMP,
       p.result,
       p.reason
FROM locked_application AS a
CROSS JOIN input AS p
JOIN applicationdocument AS d
  ON d.application_id = a.application_id
 AND d.document_id = p.document_id
JOIN checktype AS c
  ON c.check_type_id = p.check_type_id
WHERE a.status IN ('Submitted', 'Needs_info')
  AND c.subject = 'DOCUMENT'
  AND (
      (c.code = 'SALE_CONTRACT_VALID'
       AND d.type_id = 4
       AND a.application_type = 'Sale')
      OR
      (c.code = 'INHERITANCE_RIGHT'
       AND d.type_id = 5
       AND a.application_type = 'Inheritance')
      OR
      (c.code = 'PAYMENT_CONFIRMED'
       AND d.type_id = 6)
  )
RETURNING *;

COMMIT;