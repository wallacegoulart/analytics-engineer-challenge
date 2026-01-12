with enriched as (
    select * from {{ ref('int_tickets_enriched') }}
),

metrics as (
    select * from {{ ref('stg_ticket_metrics') }}
),

final as (
    select
        e.ticket_id,
        e.ticket_type,
        e.service_type,
        e.priority,
        e.status,
        e.channel,
        e.created_at,
        e.updated_at,
        e.organization_id,
        e.assignee_id,
        e.organization_name,
        e.assignee_name,
        
        m.reply_time_in_minutes,
        m.requester_wait_time_in_minutes,
        m.on_hold_time_in_minutes,
        m.satisfaction_score,
        m.reopens,
        m.replies,
        m.solved_at,
        
        -- Derived metrics
        case 
            when m.solved_at is not null then 
                extract(epoch from (m.solved_at - e.created_at))/60 
            else null 
        end as resolution_time_minutes

    from enriched e
    left join metrics m on e.ticket_id = m.ticket_id
)

select * from final
