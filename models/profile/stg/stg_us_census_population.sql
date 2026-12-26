{# 米国の地域ごとの人口（ACS の B01001、性別・年齢別）。us_census の表をこのデータセットの raw とみなす #}

select
    geo_id,
    "B01001_001E" as population,
    {{ sum_columns([3, 4, 5, 27, 28, 29]) }} as population_under_15,
    {{ sum_columns(range(20, 26) | list + range(44, 50) | list) }} as population_65_over,
    {{ sum_columns(range(23, 26) | list + range(47, 50) | list) }} as population_75_over
from us_census.acs.b01001
where area_level = 'block_group'
