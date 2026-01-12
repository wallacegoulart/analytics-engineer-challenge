with source as (
    select * from {{ source('support', 'ticket_metrics') }}
),

renamed as (
    select distinct on (id)
        id as metric_id,
        ticket_id,
        reopens,
        replies,
        reply_time_in_minutes,
        requester_wait_time_in_minutes,
        on_hold_time_in_minutes,
        satisfaction_score,
        cast(created_at as timestamp) as created_at,
        cast(assigned_at as timestamp) as assigned_at,
        cast(solved_at as timestamp) as solved_at,
        cast(assignee_updated_at as timestamp) as assignee_updated_at
    from source
    order by id, created_at desc
)

select * from renamed
