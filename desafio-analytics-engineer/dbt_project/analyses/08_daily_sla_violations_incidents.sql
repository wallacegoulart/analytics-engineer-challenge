with violations as (
    select * from {{ ref('int_sla_violations') }}
),
tickets as (
    select ticket_id, ticket_type from {{ ref('fct_tickets') }}
)

select 
     date(v.event_time) as violation_date,
     count(*) as violations_count
from violations v
join tickets t on v.ticket_id = t.ticket_id
where t.ticket_type = 'incident'
group by 1
order by 1
