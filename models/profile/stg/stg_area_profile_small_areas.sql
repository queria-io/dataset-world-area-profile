{# 日本の町丁目の人口・世帯。area_profile の表をこのデータセットの raw とみなす。
   面積は 0.001 km² の単位に丸めてあり、小さい町丁目の人口密度が狂うので、e_stat の境界の表から取る #}

select
    'JP' as country_code,
    key_code as area_code,
    prefecture as region_name,
    city_and_county as locality_name,
    area_name,
    census_population as population,
    census_households as households,
    census_population_under_15 as population_under_15,
    census_population_15_64 as population_15_64,
    census_population_65_over as population_65_over,
    census_population_75_over as population_75_over
from area_profile.profile.indicators_by_small_area
