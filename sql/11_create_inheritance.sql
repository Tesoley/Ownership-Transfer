BEGIN;

INSERT INTO application
    (application_id, number, vehicle_id,
     application_type, created_by, status, created_at)
VALUES
    (200002, 'TEST-INHERITANCE-200002', 200002,
     'Inheritance', 101, 'Submitted', CURRENT_TIMESTAMP);

INSERT INTO inheritanceapplication
    (application_id, heir_id, previous_owner_id, relationship)
VALUES
    (200002, 12, 11, 'брат');

COMMIT;