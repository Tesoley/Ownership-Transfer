WITH target AS (
    SELECT *
    FROM application
        WHERE application_id = 1
),
required_documents AS (
    SELECT a.application_id, r.type_id, r.person_id
    FROM target AS a
    JOIN saleapplication AS s
      ON s.application_id = a.application_id
    CROSS JOIN LATERAL (
        VALUES
            (1, s.seller_id),
            (2, s.seller_id),
            (1, s.buyer_id),
            (2, s.buyer_id),
            (3, NULL::integer),
            (4, NULL::integer),
            (6, NULL::integer)
    ) AS r(type_id, person_id)
    WHERE a.application_type = 'Sale'

    UNION ALL

    SELECT a.application_id, r.type_id, r.person_id
    FROM target AS a
    JOIN inheritanceapplication AS i
      ON i.application_id = a.application_id
    CROSS JOIN LATERAL (
        VALUES
            (1, i.heir_id),
            (2, i.heir_id),
            (3, NULL::integer),
            (5, NULL::integer),
            (6, NULL::integer)
    ) AS r(type_id, person_id)
    WHERE a.application_type = 'Inheritance'
)
SELECT r.application_id,
       dt.name AS missing_document,
       r.person_id,
       p.full_name
FROM required_documents AS r
JOIN documenttype AS dt
  ON dt.type_id = r.type_id
LEFT JOIN person AS p
  ON p.person_id = r.person_id
WHERE NOT EXISTS (
    SELECT 1
    FROM applicationdocument AS d
    WHERE d.application_id = r.application_id
      AND d.type_id = r.type_id
      AND d.person_id IS NOT DISTINCT FROM r.person_id
)
ORDER BY r.type_id, r.person_id;