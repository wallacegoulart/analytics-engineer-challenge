select 
    organization_name, 
    avg(requester_wait_time_in_minutes) as avg_wait_time
from {{ ref('fct_tickets') }}
where organization_name is not null
group by 1
order by 2 desc
limit 10
