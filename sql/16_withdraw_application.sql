-- відкликання заяви

begin;

-- 1) відкликаю заяву 3 (needs_info) з причиною
update application
set status = 'Withdraw',
    closed_at = current_timestamp,
    close_reason = 'сторони передумали'
where application_id = 3
  and status in ('Submitted', 'Needs_info');

-- 2) відкликаю заяву 200001 (submitted) без причини
update application
set status = 'Withdraw',
    closed_at = current_timestamp,
    close_reason = null
where application_id = 200001
  and status in ('Submitted', 'Needs_info');

-- 3) пробую відкликати завершену заяву 1
update application
set status = 'Withdraw',
    closed_at = current_timestamp
where application_id = 1
  and status in ('Submitted', 'Needs_info');

commit;

-- перевірка (статуси заяв, поточні власники їхніх авто)
select a.application_id, a.status, a.closed_at, a.close_reason,
       o.person_id as current_owner
from application as a
join ownership as o
  on o.vehicle_id = a.vehicle_id
 and o.valid_to is null
where a.application_id in (1, 3, 200001)
order by a.application_id;
