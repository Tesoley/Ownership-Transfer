-- завершення заяви та передача власності

-- стан до:
select a.application_id, a.status, o.person_id, p.full_name,
       o.valid_from, o.valid_to
from application as a
join ownership as o
  on o.vehicle_id = a.vehicle_id
join person as p
  on p.person_id = o.person_id
where a.application_id = 1
order by o.ownership_id;

--
begin;

select application_id, status
from application
where application_id = 1
for update;

with input as (
    select 1 as application_id, 300001 as new_ownership_id
),
target as (
    select a.application_id, a.vehicle_id, a.application_type, a.status,
           case when a.application_type = 'Sale' then s.seller_id
                else i.previous_owner_id end as from_person,
           case when a.application_type = 'Sale' then s.buyer_id
                else i.heir_id end as to_person
    from application as a
    join input as p
      on p.application_id = a.application_id
    left join saleapplication as s
      on s.application_id = a.application_id
    left join inheritanceapplication as i
      on i.application_id = a.application_id
),
document_rules (application_type, type_id, who) as (
    values
        ('Sale', 1, 'from'),
        ('Sale', 2, 'from'),
        ('Sale', 1, 'to'),
        ('Sale', 2, 'to'),
        ('Sale', 3, 'none'),
        ('Sale', 4, 'none'),
        ('Sale', 6, 'none'),
        ('Inheritance', 1, 'to'),
        ('Inheritance', 2, 'to'),
        ('Inheritance', 3, 'none'),
        ('Inheritance', 5, 'none'),
        ('Inheritance', 6, 'none')
),
check_rules (application_type, code, who) as (
    values
        ('Sale', 'PERSON_IDENTITY', 'from'),
        ('Sale', 'PERSON_IDENTITY', 'to'),
        ('Sale', 'CURRENT_OWNER', 'none'),
        ('Sale', 'VEHICLE_STATUS', 'none'),
        ('Sale', 'SALE_CONTRACT_VALID', 'none'),
        ('Sale', 'PAYMENT_CONFIRMED', 'none'),
        ('Inheritance', 'PERSON_IDENTITY', 'to'),
        ('Inheritance', 'CURRENT_OWNER', 'none'),
        ('Inheritance', 'VEHICLE_STATUS', 'none'),
        ('Inheritance', 'INHERITANCE_RIGHT', 'none'),
        ('Inheritance', 'PAYMENT_CONFIRMED', 'none')
),
missing_documents as (
    select r.type_id
    from target as t
    join document_rules as r
      on r.application_type = t.application_type
    where not exists (
        select 1
        from applicationdocument as d
        where d.application_id = t.application_id
          and d.type_id = r.type_id
          and d.person_id is not distinct from
              case r.who when 'from' then t.from_person
                         when 'to' then t.to_person end
    )
),
failed_checks as (
    select r.code
    from target as t
    join check_rules as r
      on r.application_type = t.application_type
    where coalesce((
        select v.result
        from verification as v
        join checktype as c
          on c.check_type_id = v.check_type_id
        where v.application_id = t.application_id
          and c.code = r.code
          and v.person_id is not distinct from
              case r.who when 'from' then t.from_person
                         when 'to' then t.to_person end
        order by v.checked_at desc, v.verification_id desc
        limit 1
    ), 'Fail') != 'Pass'
),
ready as (
    select t.application_id, t.vehicle_id, t.to_person,
           o.ownership_id as old_ownership_id
    from target as t
    join ownership as o
      on o.vehicle_id = t.vehicle_id
     and o.person_id = t.from_person
     and o.valid_to is null
    where t.status = 'Submitted'
      and t.to_person is not null
      and not exists (select 1 from missing_documents)
      and not exists (select 1 from failed_checks)
),
closed_ownership as (
    update ownership as o
    set valid_to = current_date
    from ready as r
    where o.ownership_id = r.old_ownership_id
    returning r.application_id, r.vehicle_id, r.to_person
),
new_ownership as (
    insert into ownership
        (ownership_id, vehicle_id, person_id,
         application_id, valid_from, valid_to)
    select p.new_ownership_id, c.vehicle_id, c.to_person,
           c.application_id, current_date, null
    from closed_ownership as c
    cross join input as p
    returning application_id
)
update application as a
set status = 'Completed',
    closed_at = current_timestamp
from new_ownership as n
where a.application_id = n.application_id
returning a.application_id, a.status, a.closed_at;

commit;

-- перевірка після:
select a.application_id, a.status, o.person_id, p.full_name,
       o.valid_from, o.valid_to
from application as a
join ownership as o
  on o.vehicle_id = a.vehicle_id
join person as p
  on p.person_id = o.person_id
where a.application_id = 1
order by o.ownership_id;
