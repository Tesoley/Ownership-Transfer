insert into documenttype (type_id, name)
values
    (1, 'Паспорт або ID-картка'),
    (2, 'РНОКПП'),
    (3, 'Свідоцтво про реєстрацію авто'),
    (4, 'Договір купівлі-продажу'),
    (5, 'Свідоцтво про право на спадщину'),
    (6, 'Квитанція про оплату послуги');

insert into checktype (check_type_id, code, name, source_registry, subject, is_blocking)
values
    (1, 'PERSON_IDENTITY', 'Перевірка особи', 'demo_person_registry', 'PERSON', true),
    (2, 'CURRENT_OWNER', 'Перевірка поточного власника', 'demo_vehicle_registry', 'VEHICLE', true),
    (3, 'VEHICLE_STATUS', 'Перевірка розшуку та обмежень авто', 'demo_vehicle_registry', 'VEHICLE', true),
    (4, 'SALE_CONTRACT_VALID', 'Перевірка договору купівлі-продажу', 'demo_document_registry', 'DOCUMENT', true),
    (5, 'INHERITANCE_RIGHT', 'Перевірка права на спадщину', 'demo_inheritance_registry', 'DOCUMENT', true),
    (6, 'PAYMENT_CONFIRMED', 'Перевірка оплати послуги', 'demo_payment_registry', 'DOCUMENT', true);

insert into person (person_id, full_name, tax_id)
values
    (1, 'Адріан Дашенко', '7066314510'),
    (2, 'Симон Артим', '6859735145'),
    (3, 'Габріель Харитоненки', '1643467293'),
    (4, 'Кароліна Маньківська', '8771456693'),
    (5, 'Зиновій Стеценко', '5657336161'),
    (6, 'Опанас Яковлів', '3573214126'),
    (7, 'Марк Дідківський', '7076990508'),
    (8, 'Іоанна Туган-Барановська', '3165713344'),
    (9, 'Зорян Кучерявенко', '4578858686'),
    (10, 'Анжеліна Запорожченко', '2385460992'),
    (11, 'Анжела Щурат', '6082758721'),
    (12, 'Корнелій Ястржембський', '2430511337'),
    (13, 'Самійло Овчарук', '1400410595'),
    (14, 'Фаїна Стрижеус', '8202850831'),
    (15, 'Зінаїда Аніщенко', '5787761849'),
    (16, 'Болеслав Шинкар', '5040156022'),
    (17, 'Юстина Гаврилюк', '5007650466'),
    (18, 'Емма Решетняк', '7646032228'),
    (19, 'Жасмін Ятченко', '4568136387'),
    (20, 'Савелій Мацюк', '6762631977');

insert into vehicle (vehicle_id, vin, make, model, year)
values
    (1, 'TEST0000000000001', 'MINI', 'Cooper', 2020),
    (2, 'TEST0000000000002', 'Lexus', 'RX 350', 2021),
    (3, 'TEST0000000000003', 'Porsche', '911 GT3 RS', 2025),
    (4, 'TEST0000000000004', 'BMW', 'M5', 2025),
    (5, 'TEST0000000000005', 'Volkswagen', 'Golf', 2008),
    (6, 'TEST0000000000006', 'Daewoo', 'Lanos', 2004),
    (7, 'TEST0000000000007', 'Mercedes-Benz', 'G 63 AMG', 2025),
    (8, 'TEST0000000000008', 'Toyota', 'Camry', 2017),
    (9, 'TEST0000000000009', 'Ferrari', 'F40', 1990),
    (10, 'TEST0000000000010', 'Renault', 'Megane', 2012);

insert into registrar (registrar_id, full_name)
values
    (101, 'Роман Білоцерківець'),
    (102, 'Лана Шавель'),
    (103, 'Добромила Прокопів'),
    (104, 'Аскольд Волинець'),
    (105, 'Владислав Андрусяк');

insert into application (application_id, number, vehicle_id, application_type, created_by, status, created_at, closed_at, close_reason)
values
    (1, 'SALE_2026_001', 1, 'Sale', 101, 'Submitted', '2026-11-30 09:00:00+02:00', null, null),
    (2, 'SALE_2026_002', 2, 'Sale', 102, 'Submitted', '2026-11-30 09:30:00+02:00', null, null),
    (3, 'SALE_2026_003', 3, 'Sale', 103, 'Submitted', '2026-11-30 10:00:00+02:00', null, null),
    (4, 'SALE_2026_004', 4, 'Sale', 104, 'Submitted', '2026-11-30 10:30:00+02:00', null, null),
    (5, 'SALE_2026_005', 5, 'Sale', 105, 'Submitted', '2026-11-30 11:00:00+02:00', null, null),
    (6, 'INHERITANCE_2026_006', 6, 'Inheritance', 101, 'Submitted', '2026-11-30 11:30:00+02:00', null, null),
    (7, 'INHERITANCE_2026_007', 7, 'Inheritance', 102, 'Submitted', '2026-11-30 12:00:00+02:00', null, null),
    (8, 'INHERITANCE_2026_008', 8, 'Inheritance', 103, 'Submitted', '2026-11-30 12:30:00+02:00', null, null),
    (9, 'INHERITANCE_2026_009', 9, 'Inheritance', 104, 'Submitted', '2026-11-30 13:00:00+02:00', null, null),
    (10, 'INHERITANCE_2026_010', 10, 'Inheritance', 105, 'Submitted', '2026-11-30 13:30:00+02:00', null, null);

insert into saleapplication (application_id, seller_id, buyer_id)
values
    (1, 1, 2),
    (2, 3, 4),
    (3, 5, 6),
    (4, 7, 8),
    (5, 9, 10);

insert into inheritanceapplication (application_id, heir_id, previous_owner_id, relationship)
values
    (6, 12, 11, 'брат'),
    (7, 14, 13, 'дружина'),
    (8, 16, 15, 'чоловік'),
    (9, 18, 17, 'донька'),
    (10, 20, 19, 'син');

insert into ownership (ownership_id, vehicle_id, person_id, application_id, valid_from, valid_to)
values
    (1, 1, 1, null, '2021-01-10', null),
    (2, 2, 3, null, '2023-09-15', null),
    (3, 3, 5, null, '2025-12-25', null),
    (4, 4, 7, null, '2026-03-19', null),
    (5, 5, 9, null, '2010-06-10', null),
    (6, 6, 11, null, '2014-10-29', null),
    (7, 7, 13, null, '2025-12-06', null),
    (8, 8, 15, null, '2019-11-30', null),
    (9, 9, 17, null, '1998-05-05', null),
    (10, 10, 19, null, '2015-02-18', null);
