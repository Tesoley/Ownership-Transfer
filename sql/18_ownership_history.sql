-- історія власників автомобіля

with input as (
    select 'TEST0000000000006' as vin
)
select v.vin, v.make, v.model,
       p.person_id, p.full_name,
       o.valid_from, o.valid_to,
       case when o.valid_to is null then 'поточний'
            else 'попередній' end as owner_state,
       a.number as application_number,
       a.application_type,
       a.closed_at
from input as i
join vehicle as v
  on v.vin = i.vin
join ownership as o
  on o.vehicle_id = v.vehicle_id
join person as p
  on p.person_id = o.person_id
left join application as a
  on a.application_id = o.application_id
order by o.valid_from, o.ownership_id;

