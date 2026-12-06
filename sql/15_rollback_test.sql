-- відкат переоформлення після помилки

-- стан до транзакції
select a.application_id, a.status, o.ownership_id, o.person_id, o.valid_to
from application as a
join ownership as o
  on o.vehicle_id = a.vehicle_id
where a.application_id = 6
order by o.ownership_id;

-- крок 1
begin;

select application_id
from application
where application_id = 6
for update;

update ownership
set valid_to = current_date
where vehicle_id = 6
  and person_id = 11
  and valid_to is null;

update application
set status = 'Completed',
    closed_at = current_timestamp
where application_id = 6;

select a.application_id, a.status, o.ownership_id, o.person_id, o.valid_to
from application as a
join ownership as o
  on o.vehicle_id = a.vehicle_id
where a.application_id = 6
order by o.ownership_id;

-- крок 2
insert into ownership
    (ownership_id, vehicle_id, person_id,
     application_id, valid_from, valid_to)
values
    (1, 6, 12, 6, current_date, null);

-- крок 3
rollback;


-- після відкату
select a.application_id, a.status, o.ownership_id, o.person_id, o.valid_to
from application as a
join ownership as o
  on o.vehicle_id = a.vehicle_id
where a.application_id = 6
order by o.ownership_id;
