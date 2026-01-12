with events as (
    select * from {{ ref('stg_ticket_sla_events') }}
),

parsed as (
    select
        cast(jsonb_extract_path_text(cast(sla as jsonb), 'policy_id') as integer) as policy_id,
        jsonb_extract_path_text(cast(sla as jsonb), 'policy_title') as policy_title
    from events
)

select distinct * from parsed
where policy_id is not null
