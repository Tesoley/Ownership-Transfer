BEGIN;

WITH input AS (
    SELECT *
    FROM (
VALUES (
    200016,
    200001,
    2,
    2,
    'TEST-BUYER-TAX'
)
    ) AS v(document_id, application_id, type_id,
           person_id, document_ref)
),
locked_application AS (
    SELECT a.*
    FROM application AS a
    JOIN input AS p
      ON p.application_id = a.application_id
    FOR UPDATE OF a
)
INSERT INTO applicationdocument
    (document_id, application_id, type_id,
     person_id, submitted_at, document_ref)
SELECT p.document_id,
       a.application_id,
       p.type_id,
       p.person_id,
       CURRENT_TIMESTAMP,
       p.document_ref
FROM locked_application AS a
CROSS JOIN input AS p
LEFT JOIN saleapplication AS s
  ON s.application_id = a.application_id
LEFT JOIN inheritanceapplication AS i
  ON i.application_id = a.application_id
WHERE a.status IN ('Submitted', 'Needs_info')
  AND (
      (
          a.application_type = 'Sale'
          AND (
              (p.type_id IN (1, 2)
               AND p.person_id IN (s.seller_id, s.buyer_id))
              OR
              (p.type_id IN (3, 4, 6)
               AND p.person_id IS NULL)
          )
      )
      OR
      (
          a.application_type = 'Inheritance'
          AND (
              (p.type_id IN (1, 2)
               AND p.person_id = i.heir_id)
              OR
              (p.type_id IN (3, 5, 6)
               AND p.person_id IS NULL)
          )
      )
  )
RETURNING *;

COMMIT;