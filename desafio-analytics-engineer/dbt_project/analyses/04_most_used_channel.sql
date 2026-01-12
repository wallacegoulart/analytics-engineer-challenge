select channel, count(*) as quantity
from {{ ref('fct_tickets') }}
group by 1
order by 2 desc
limit 1
