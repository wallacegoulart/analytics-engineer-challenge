with violations as (
    select * from {{ ref('int_sla_violations') }}
)
select 
    policy_title, 
    count(*) as violations_count
from violations
group by 1
order by 2 desc
limit 1
