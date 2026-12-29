{# CBS の2026年の近隣。面積は陸地のみ。65〜79歳と80歳以上から75歳以上は求められない。
   出典 CBS、境界 © Kadaster / Centraal Bureau voor de Statistiek, 2026 (CC BY 4.0) #}
{{ config(enabled='NL' in var('countries')) }}

select
    'NL' as country_code,
    area_code,
    'Nederland' as region_name,
    municipality_name as locality_name,
    area_name,
    land_area_ha / 100.0 as area_km2,
    population,
    households,
    population_under_15,
    population_15_64,
    population_65_over,
    null::integer as population_75_over,
    geometry
from cbs.regional.indicators_by_area_annual
where year = 2026 and area_level = 'buurt' and geometry is not null
