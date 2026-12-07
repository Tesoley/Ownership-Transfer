
drop index if exists ownership_person_idx;
analyze;

-- статистика заяв за типами та статусами
select application_type, status, count(*) as applications
from application
group by application_type, status
order by application_type, status;

-- План запиту 1
explain (analyze, buffers)
select application_type, status, count(*) as applications
from application
group by application_type, status
order by application_type, status;

--2: історія власності однієї особи (особа 1100003 мала двох власників авто)
select v.vin, v.make, v.model, o.valid_from, o.valid_to
from ownership as o
join vehicle as v
  on v.vehicle_id = o.vehicle_id
where o.person_id = 1100003
order by o.valid_from;

-- План запиту 2
explain (analyze, buffers)
select v.vin, v.make, v.model, o.valid_from, o.valid_to
from ownership as o
join vehicle as v
  on v.vehicle_id = o.vehicle_id
where o.person_id = 1100003
order by o.valid_from;