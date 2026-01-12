with int_policies as (
    select * from {{ ref('int_sla_policies') }}
)
select * from int_policies
