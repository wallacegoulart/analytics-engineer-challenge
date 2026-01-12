with stg as (
    select * from {{ ref('stg_organizations') }}
)
select * from stg
