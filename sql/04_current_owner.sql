with search_by_vin as (
	select p.person_id, p.full_name, v.make, v.model,v.vin
	from ownership as o
	join person as p on p.person_id = o.person_id
	join vehicle as v on v.vehicle_id = o.vehicle_id
	where o.valid_to is null and v.vin = 'TEST0000000000001'
	)
	select person_id, full_name, make, model, vin
	from search_by_vin;