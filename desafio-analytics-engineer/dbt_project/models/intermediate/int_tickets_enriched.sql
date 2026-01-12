with tickets as (
    select * from {{ ref('stg_tickets') }}
),

users as (
    select * from {{ ref('stg_users') }}
),

organizations as (
    select * from {{ ref('stg_organizations') }}
),

enriched as (
    select
        t.ticket_id,
        t.ticket_type,
        t.priority,
        t.status,
        t.channel,
        t.description,
        t.created_at,
        t.updated_at,
        t.assignee_id,
        u.name as assignee_name,
        t.organization_id,
        o.name as organization_name,
        t.group_id,
        
        -- Custom field parsing for Service Type (ID=1)
        -- Assuming custom_fields is a JSONB array of objects like [{"id": 1, "value": "..."}]
        -- We need to extract the element where id=1
        -- This logic depends on Postgres JSON functions
        (select value->>'value' 
         from jsonb_array_elements(t.custom_fields::jsonb) 
         where (value->>'id')::int = 1
         limit 1) as service_type

    from tickets t
    left join users u on t.assignee_id = u.user_id
    left join organizations o on t.organization_id = o.organization_id
)

select * from enriched
