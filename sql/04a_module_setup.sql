BEGIN;

INSERT INTO vehicle
    (vehicle_id, vin, make, model, year)
VALUES
    (200001, 'TEST0000000200001', 'Test', 'Demo', 2020);

INSERT INTO ownership
    (ownership_id, vehicle_id, person_id,
     application_id, valid_from, valid_to)
VALUES
    (200001, 200001, 1, NULL, CURRENT_DATE, NULL);

INSERT INTO application
    (application_id, number, vehicle_id,
     application_type, created_by, status, created_at)
VALUES
    (200001, 'TEST-SALE-200001', 200001,
     'Sale', 101, 'Submitted', CURRENT_TIMESTAMP);

INSERT INTO saleapplication
    (application_id, seller_id, buyer_id)
VALUES
    (200001, 1, 2);

INSERT INTO vehicle
    (vehicle_id, vin, make, model, year)
VALUES
    (200002, 'TEST0000000200002', 'Test', 'Inheritance', 2020);

INSERT INTO ownership
    (ownership_id, vehicle_id, person_id,
     application_id, valid_from, valid_to)
VALUES
    (200002, 200002, 11, NULL, CURRENT_DATE, NULL);

COMMIT;

