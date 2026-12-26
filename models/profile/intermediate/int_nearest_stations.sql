{# 地域の点から、同じ国の一番近い駅までの球面距離。1 行が地域 1 つ。
   点を半径 1 の球の上の座標にし、すべての駅との直線距離の最小を取ってから、弧の長さに直す。
   駅から何百 km も離れた地域があるので、近くだけを探す方法は使わない #}

with areas as (
    select a.country_code, a.area_code, {{ on_sphere('a') }}
    from {{ ref('int_areas') }} as a
),

stations as (
    select f.country_code, {{ on_sphere('f') }}
    from {{ ref('int_facilities') }} as f
    where f.kind = 'station'
)

select
    a.country_code,
    a.area_code,
    -- 6371000 は地球の平均半径（m）
    2 * 6371000 * asin(sqrt(min((a.x - s.x) ** 2 + (a.y - s.y) ** 2 + (a.z - s.z) ** 2)) / 2) as nearest_station_distance_m
from areas as a
join stations as s on a.country_code = s.country_code
group by a.country_code, a.area_code
