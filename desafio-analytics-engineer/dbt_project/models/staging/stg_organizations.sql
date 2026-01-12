with source as (
    select * from {{ source('support', 'organizations') }}
),

renamed as (
    select distinct on (id)
        id as organization_id,
        name,
        external_id,
        created_at,
        updated_at
    from source
    order by id, updated_at desc
)

select * from renamed
