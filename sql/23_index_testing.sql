
drop index if exists ownership_person_idx;
analyze ownership;

-- до індексу уло
explain (analyze, buffers)
select v.vin, v.make, v.model, o.valid_from, o.valid_to
from ownership as o
join vehicle as v
  on v.vehicle_id = o.vehicle_id
where o.person_id = 1100003
order by o.valid_from;

-- результат ДО (кількість рядків і контрольна сума)
select count(*) as result_rows,
       sum(o.ownership_id) as id_sum
from ownership as o
join vehicle as v
  on v.vehicle_id = o.vehicle_id
where o.person_id = 1100003;

-- створення індексу
create index ownership_person_idx on ownership (person_id);
analyze ownership;

-- вжде після індексу
explain (analyze, buffers)
select v.vin, v.make, v.model, o.valid_from, o.valid_to
from ownership as o
join vehicle as v
  on v.vehicle_id = o.vehicle_id
where o.person_id = 1100003
order by o.valid_from;

-- результат ПІСЛЯ (має збігатися з результатом ДО)
select count(*) as result_rows,
       sum(o.ownership_id) as id_sum
from ownership as o
join vehicle as v
  on v.vehicle_id = o.vehicle_id
where o.person_id = 1100003;

-- tradeof  індексу
select pg_size_pretty(pg_relation_size('ownership_person_idx')) as index_size,
       pg_size_pretty(pg_relation_size('ownership')) as table_size;