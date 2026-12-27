{# 数える施設と駅。同じ表を 2 回読むので、先に取り出す。
   英国の駅だけは公的な一覧から取る。Overture の英国の駅は実際の 3 倍以上あり、廃止された駅を多く含むので、最寄り駅までの距離が短くなる #}

select * from {{ ref('stg_overturemaps_facilities') }}
where kind is not null
  and not (country_code = 'GB' and kind = 'station')

union all by name

select * from {{ ref('stg_alltheplaces_stations') }}
