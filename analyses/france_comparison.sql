-- insee と world_area_profile を接続して実行する。国別に人口・世帯の共通指標を並べる。
-- 例: この結果を comparison とし、JP の 13101008002 に似たフランスの市町村を探す。
-- select f.*, list_distance(f.features, t.features) as distance
-- from comparison f cross join comparison t
-- where f.country_code = 'FR' and t.country_code = 'JP' and t.area_code = '13101008002'
-- order by distance, f.area_code limit 10
with areas as (
    select country_code, area_code, region_name, locality_name, area_name,
           population_density, population, households, population_under_15,
           population_15_64, population_65_over
    from world_area_profile.profile.indicators_by_small_area
    union all
    select country_code, area_code, region_name, locality_name, area_name,
           population / nullif(area_km2, 0), population, households, population_under_15,
           population_15_64, population_65_over
    from {{ ref('stg_insee_areas') }}
),
logged as (
    select *,
        population_under_15 + population_15_64 + population_65_over as with_age,
        ln(1 + population_density) as density,
        ln(1 + 100.0 * population_under_15 / with_age) as young,
        ln(1 + 100.0 * population_65_over / with_age) as older,
        ln(1 + population / households) as size
    from areas
    where population >= 50 and households > 0 and population_density is not null
      and population_under_15 + population_15_64 + population_65_over > 0
),
-- 既存の検索ベクトルの 1・2・3・5 番目と同じ基準。フランスは基準に含めない。
standardized as (
    select *,
       [
           {% for metric in ['density', 'young', 'older', 'size'] -%}
           ({{ metric }} - avg({{ metric }}) filter (country_code != 'FR') over ())
             / stddev_pop({{ metric }}) filter (country_code != 'FR') over (){{ ',' if not loop.last }}
           {% endfor %}
       ]::float[] as features
    from logged
)
-- 既存国は浮動小数点の集計順にも影響されないよう、公表済みの値をそのまま使う。
select s.country_code, s.area_code, s.region_name, s.locality_name, s.area_name,
       s.population_density, s.population, s.households, s.population_under_15, s.population_65_over,
       case when s.country_code = 'FR' then s.features
            else [v.features[1], v.features[2], v.features[3], v.features[5]] end as features
from standardized s
left join world_area_profile.profile.small_area_features v using (country_code, area_code)
where s.country_code = 'FR' or v.area_code is not null
