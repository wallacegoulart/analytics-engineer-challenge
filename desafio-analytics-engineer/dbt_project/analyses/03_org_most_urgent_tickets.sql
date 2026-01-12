select 
    organization_name, 
    count(*) as urgent_tickets_count
from {{ ref('fct_tickets') }}
where priority = 'urgent'
group by 1
order by 2 desc
limit 1
