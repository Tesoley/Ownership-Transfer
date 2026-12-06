-- модуль 3: тестові дані
begin;

-- заява 1 (продаж): додаю три перевірки
insert into verification
    (verification_id, application_id, check_type_id, registrar_id,
     person_id, document_id, checked_at, result, reason)
values
    (300001, 1, 1, 101, 1,    null,   current_timestamp, 'Pass', 'особу продавця перевірено'),
    (300002, 1, 2, 101, null, null,   current_timestamp, 'Pass', 'поточного власника перевірено'),
    (300003, 1, 4, 101, null, 200007, current_timestamp, 'Pass', 'договір перевірено');

-- заява 6 (спадщина): додаю всі п'ять перевірок
insert into verification
    (verification_id, application_id, check_type_id, registrar_id,
     person_id, document_id, checked_at, result, reason)
values
    (300004, 6, 1, 101, 12,   null,   current_timestamp, 'Pass', 'особу спадкоємця перевірено'),
    (300005, 6, 2, 101, null, null,   current_timestamp, 'Pass', 'поточного власника перевірено'),
    (300006, 6, 3, 101, null, null,   current_timestamp, 'Pass', 'обмежень авто не знайдено'),
    (300007, 6, 5, 101, null, 200013, current_timestamp, 'Pass', 'право на спадщину перевірено'),
    (300008, 6, 6, 101, null, 200012, current_timestamp, 'Pass', 'оплату перевірено');

-- заява 3: для прикладу відкликання зі статусом needs_info
update application
set status = 'Needs_info'
where application_id = 3;

commit;

-- контроль для перевірки результатів:
select v.application_id, c.code, v.person_id, v.result
from verification as v
join checktype as c
  on c.check_type_id = v.check_type_id
where v.application_id in (1, 6)
order by v.application_id, c.check_type_id, v.person_id;