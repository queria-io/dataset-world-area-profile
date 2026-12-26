{# 数える施設と駅。同じ表を 2 回読むので、先に取り出す #}

select * from {{ ref('stg_overturemaps_facilities') }}
where kind is not null
