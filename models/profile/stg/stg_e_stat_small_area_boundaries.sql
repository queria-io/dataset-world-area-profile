{# 日本の町丁目の境界。e_stat の表をこのデータセットの raw とみなす #}

select
    'JP' as country_code,
    key_code as area_code,
    geometry
from e_stat.boundary.small_area_boundaries
