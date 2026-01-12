select 
    assignee_name, 
    avg(reply_time_in_minutes) as avg_reply_time
from {{ ref('fct_tickets') }}
where assignee_name is not null
group by 1
order by 2 asc
