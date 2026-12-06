BEGIN;

WITH input AS (
    SELECT *
    FROM (
        VALUES (6, 'брат'::text)
    ) AS v(application_id, relationship)
),
locked_application AS (
    SELECT a.*
    FROM application AS a
    JOIN input AS p
      ON p.application_id = a.application_id
    FOR UPDATE OF a
)
UPDATE inheritanceapplication AS i
SET relationship = p.relationship
FROM locked_application AS a
CROSS JOIN input AS p
WHERE i.application_id = a.application_id
  AND a.application_type = 'Inheritance'
  AND a.status IN ('Submitted', 'Needs_info')
  AND NULLIF(BTRIM(p.relationship), '') IS NOT NULL
RETURNING i.application_id, i.relationship;

COMMIT;