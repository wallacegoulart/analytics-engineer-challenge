with stg as (
    select * from {{ ref('stg_users') }}
)
select * from stg
