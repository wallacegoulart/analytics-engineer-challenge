with source as (
    select * from {{ source('support', 'tickets') }}
),

renamed as (
    select distinct on (id)
        id as ticket_id,
        url,
        description,
        channel,
        priority,
        status,
        type as ticket_type,
        group_id,
        organization_id,
        assignee_id,
        public,
        cast(created_at as timestamp) as created_at,
        cast(updated_at as timestamp) as updated_at,
        custom_fields
    from source
    order by id, updated_at desc
)

select * from renamed
