with events as (
    select * from {{ ref('stg_ticket_sla_events') }}
),

policies as (
    select * from {{ ref('int_sla_policies') }}
),

violations as (
    select
        e.event_id,
        e.ticket_id,
        e.metric,
        e.event_time,
        e.event_type,
        -- Extract policy_id to join with dim (or just use the title from here if we trust the event)
        cast(jsonb_extract_path_text(cast(e.sla as jsonb), 'policy_id') as integer) as policy_id
    from events e
    where e.event_type = 'breach'
)

select 
    v.*,
    p.policy_title
from violations v
left join policies p on v.policy_id = p.policy_id
