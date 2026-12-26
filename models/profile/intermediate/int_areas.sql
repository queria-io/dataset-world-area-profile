{# 対象の地域。1 行が日本の町丁目か米国の block group 1 つ。境界の無い地域（水面だけの区画など）は入らない。
   longitude・latitude は境界の中にある点 #}

with areas as (
    select a.*, b.area_km2, b.geometry
    from {{ ref('stg_area_profile_small_areas') }} as a
    join {{ ref('stg_e_stat_small_area_boundaries') }} as b using (country_code, area_code)

    union all by name

    select
        a.country_code,
        a.area_code,
        a.area_names[-1] as region_name,
        -- 市や町の中に無い地域の名前。中にある地域は int_places の名前に替える
        a.area_names[-2] as locality_name,
        array_to_string(a.area_names[1:2], ', ') as area_name,
        a.area_km2,
        p.population,
        h.households,
        p.population_under_15,
        p.population - p.population_under_15 - p.population_65_over as population_15_64,
        p.population_65_over,
        p.population_75_over,
        a.geometry
    from {{ ref('stg_us_census_areas') }} as a
    join {{ ref('stg_us_census_population') }} as p using (geo_id)
    join {{ ref('stg_us_census_households') }} as h using (geo_id)
    where a.area_level = 'block_group' and a.geometry is not null
)

select
    *,
    st_x(st_pointonsurface(geometry)) as longitude,
    st_y(st_pointonsurface(geometry)) as latitude
from areas
