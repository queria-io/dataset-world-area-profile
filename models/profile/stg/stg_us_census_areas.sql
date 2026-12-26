{# 米国の block group・市や町（place）と境界。us_census の表をこのデータセットの raw とみなす。
   プエルトリコ (72) は ISO 3166-1 で別のコード (PR) を持ち、施設も PR で入っているので除く #}

select
    geo_id,
    area_level,
    'US' as country_code,
    area_code,
    -- 地域名は「Block Group 1, Census Tract 201, Autauga County, Alabama」「Abbeville city, Alabama」の形
    string_split(area_name, ', ') as area_names,
    land_area_m2 / 1e6 as area_km2,
    geometry
from us_census.geography.areas
where area_level in ('block_group', 'place')
  and state_code != '72'
