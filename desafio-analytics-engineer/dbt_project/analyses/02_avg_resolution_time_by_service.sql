select 
    service_type, 
    avg(resolution_time_minutes) as avg_resolution_time_minutes
from {{ ref('fct_tickets') }}
where status = 'closed' or status = 'solved'
group by 1
order by 2 desc
