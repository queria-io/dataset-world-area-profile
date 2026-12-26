{# 日本の町丁目の境界と面積。e_stat の表をこのデータセットの raw とみなす #}

select
    'JP' as country_code,
    key_code as area_code,
    area_m2 / 1e6 as area_km2,
    geometry
from e_stat.boundary.small_area_boundaries
