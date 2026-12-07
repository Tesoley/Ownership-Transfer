-- 1. checktype_subject_check
-- помилка: OWNER не є дозволеним subject
begin;

insert into checktype (check_type_id, code, name, source_registry, subject, is_blocking)
values (100001, 'TEST_INVALID_SUBJECT', 'Тестова перевірка', 'Тестовий реєстр', 'OWNER', true);

rollback;


-- 2. application_type_check
-- помилка: Rent не є дозволеним типом заяви
begin;

insert into application (application_id, number, vehicle_id, application_type, created_by, status, created_at)
values (100001, 'TEST-TYPE-100001', 1, 'Rent', 101, 'Rejected', '2026-12-01 10:00:00+02');

rollback;


-- 3. application_status_check
-- помилка: Draft не є дозволеним статусом
begin;

insert into application (application_id, number, vehicle_id, application_type, created_by, status, created_at)
values (100001, 'TEST-STATUS-100001', 1, 'Sale', 101, 'Draft', '2026-12-01 10:00:00+02');

rollback;


-- 4. sale_participants_check
-- помилка: продавець і покупець одна людина
begin;

insert into application (application_id, number, vehicle_id, application_type, created_by, status, created_at)
values (100001, 'TEST-SALE-100001', 1, 'Sale', 101, 'Rejected', '2026-12-01 10:00:00+02');

insert into saleapplication (application_id, seller_id, buyer_id)
values (100001, 1, 1);

rollback;


-- 5. inheritance_participants_check
-- помилка: спадкоємець і попередній власник одна людина
begin;

insert into application (application_id, number, vehicle_id, application_type, created_by, status, created_at)
values (100001, 'TEST-INHERITANCE-100001', 1, 'Inheritance', 101, 'Rejected', '2026-12-01 10:00:00+02');

insert into inheritanceapplication (application_id, heir_id, previous_owner_id, relationship)
values (100001, 1, 1, 'дитина');

rollback;


-- 6. verification_result_check
-- помилка: Unknown не є дозволеним результатом
begin;

insert into application (application_id, number, vehicle_id, application_type, created_by, status, created_at)
values (100001, 'TEST-RESULT-100001', 1, 'Sale', 101, 'Rejected', '2026-12-01 10:00:00+02');

insert into verification (verification_id, application_id, check_type_id, registrar_id, person_id, document_id, checked_at, result)
values (100001, 100001, 1, 101, 1, null, '2026-12-01 10:30:00+02', 'Unknown');

rollback;


-- 7. ownership_dates_check
-- помилка: дата завершення раніше дати початку
begin;

insert into ownership (ownership_id, vehicle_id, person_id, application_id, valid_from, valid_to)
values (100001, 1, 1, null, '2026-06-01', '2026-05-31');

rollback;

-- 8. unique index: one current owner per vehicle
-- помилка: автомобіль має двох поточних власників
begin;

insert into ownership
    (ownership_id, vehicle_id, person_id, application_id, valid_from, valid_to)
values
    (100001, 1, 1, null, '2026-12-01', null),
    (100002, 1, 2, null, '2026-12-01', null);

rollback;

-- 9. unique index: one active application per vehicle
-- помилка: дві активні заяви для одного автомобіля
begin;

insert into application
    (application_id, number, vehicle_id, application_type, created_by, status, created_at)
values
    (100001, 'TEST-ACTIVE-100001', 1, 'Sale', 101, 'Submitted', '2026-12-01 10:00:00+02'),
    (100002, 'TEST-ACTIVE-100002', 1, 'Sale', 101, 'Needs_info', '2026-12-01 11:00:00+02');

rollback;
