with source as (
    select * from {{ source('support', 'ticket_sla_events') }}
),

renamed as (
    select distinct on (id)
        id as event_id,
        ticket_id,
        metric,
        type as event_type,
        time as event_time,
        sla
    from source
    order by id, time desc
)

select * from renamed
