

begin;

insert into person (person_id, full_name, tax_id)
select 1000000 + g,
       'Тест Особа ' || g,
       'B' || lpad(g::text, 9, '0')
from generate_series(1, 200000) as g;

insert into vehicle (vehicle_id, vin, make, model, year)
select 1000000 + g,
       'BULK' || lpad(g::text, 13, '0'),
       (array['Toyota', 'BMW', 'Skoda', 'Renault', 'Kia'])[1 + g % 5],
       'Model ' || (g % 20),
       2000 + g % 26
from generate_series(1, 200000) as g;

insert into application
    (application_id, number, vehicle_id, application_type,
     created_by, status, created_at, closed_at, close_reason)
select 1000000 + g,
       'BULK-SALE-' || g,
       1000000 + g,
       'Sale',
       101 + g % 5,
       s.status,
       s.ts,
       case when s.status in ('Completed', 'Rejected', 'Withdraw')
            then s.ts + interval '2 days' end,
       case s.status
            when 'Rejected' then 'не пройдено перевірку'
            when 'Withdraw' then 'сторони передумали'
       end
from generate_series(1, 200000) as g
cross join lateral (
    select (array['Submitted', 'Needs_info', 'Completed',
                  'Rejected', 'Withdraw'])[1 + g % 5] as status,
           timestamptz '2026-01-01 09:00:00+02'
               + (g % 330) * interval '1 day' as ts
) as s;

insert into saleapplication (application_id, seller_id, buyer_id)
select 1000000 + g,
       1000000 + g,
       1000000 + (g % 200000) + 1
from generate_series(1, 200000) as g;

-- початкові власники (для Completed запис уже закритий)
insert into ownership
    (ownership_id, vehicle_id, person_id, application_id, valid_from, valid_to)
select 1000000 + g,
       1000000 + g,
       1000000 + g,
       null,
       date '2015-01-01' + (g % 2000),
       case when g % 5 = 2 then date '2021-01-01' + (g % 300) end
from generate_series(1, 200000) as g;

-- нові власники після завершених заяв
insert into ownership
    (ownership_id, vehicle_id, person_id, application_id, valid_from, valid_to)
select 2000000 + g,
       1000000 + g,
       1000000 + (g % 200000) + 1,
       1000000 + g,
       date '2021-01-01' + (g % 300),
       null
from generate_series(1, 200000) as g
where g % 5 = 2;

commit;

analyze;

-- контроль кількості доданих записів
select 'person' as table_name, count(*) as bulk_rows
from person where person_id >= 1000000
union all
select 'vehicle', count(*) from vehicle where vehicle_id >= 1000000
union all
select 'application', count(*) from application where application_id >= 1000000
union all
select 'saleapplication', count(*) from saleapplication where application_id >= 1000000
union all
select 'ownership', count(*) from ownership where ownership_id >= 1000000;