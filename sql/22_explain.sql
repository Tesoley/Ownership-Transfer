
drop index if exists ownership_person_idx;
analyze;

--статистика заяв за типами i статусами
explain (analyze, buffers)
select a.application_type,
       a.status,
       count(*) as applications,
       round(100.0 * count(*) / sum(count(*)) over (), 1) as percent_of_all,
       round(avg(extract(epoch from (a.closed_at - a.created_at)) / 86400)::numeric, 1)
           as avg_days_to_close
from application as a
group by a.application_type, a.status
order by a.application_type, a.status;

-- 2: історія власності однієї особи (особа 1100003 мала двох власників авто)
explain (analyze, buffers)
select v.vin, v.make, v.model, o.valid_from, o.valid_to
from ownership as o
join vehicle as v
  on v.vehicle_id = o.vehicle_id
where o.person_id = 1100003
order by o.valid_from;