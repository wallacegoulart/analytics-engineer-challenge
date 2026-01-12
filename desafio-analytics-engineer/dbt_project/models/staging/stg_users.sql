with source as (
    select * from {{ source('support', 'users') }}
),

renamed as (
    select distinct on (id)
        id as user_id,
        name,
        email,
        external_id,
        active,
        organization_id,
        created_at,
        updated_at
    from source
    order by id, updated_at desc
)

select * from renamed
