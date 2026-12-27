{# イングランドとウェールズの LSOA ごとの世帯数（2021 年 3 月 21 日の国勢調査）。ons の表をこのデータセットの raw とみなす #}

select
    area_code,
    total_households as households
from ons.census.households_by_size
where area_level = 'lsoa'
