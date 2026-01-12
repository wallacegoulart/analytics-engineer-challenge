with source as (
    select * from {{ source('support', 'groups') }}
),

renamed as (
    select
        id as group_id,
        name,
        description,
        created_at,
        updated_at
    from source
)

select * from renamed
