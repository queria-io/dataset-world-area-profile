{# 米国の地域ごとの世帯数（ACS の B11001）。us_census の表をこのデータセットの raw とみなす #}

select
    geo_id,
    "B11001_001E" as households
from us_census.acs.b11001
where area_level = 'block_group'
