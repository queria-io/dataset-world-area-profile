{# 対象の地域。1 行が日本の町丁目・米国の block group・イングランドとウェールズの LSOA・オランダの近隣のどれか 1 つ。境界の無い地域（水面だけの区画など）は入らない。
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

    union all by name

    select
        'GB' as country_code,
        a.area_code,
        r.area_name as region_name,
        l.area_name as locality_name,
        a.area_name,
        a.area_km2,
        p.population,
        h.households,
        p.population_under_15,
        p.population - p.population_under_15 - p.population_65_over as population_15_64,
        p.population_65_over,
        p.population_75_over,
        a.geometry
    from {{ ref('stg_ons_areas') }} as a
    join {{ ref('stg_ons_areas') }} as l on l.area_level = 'local_authority' and a.local_authority_code = l.area_code
    join {{ ref('stg_ons_areas') }} as r on r.area_level in ('region', 'country') and a.region_code = r.area_code
    join {{ ref('stg_ons_population') }} as p on a.area_code = p.area_code
    join {{ ref('stg_ons_households') }} as h on a.area_code = h.area_code
    where a.area_level = 'lsoa'

    {% if 'NL' in var('countries') %}
    union all by name

    select * from {{ ref('stg_cbs_areas') }}
    {% endif %}
)

select
    *,
    st_x(st_pointonsurface(geometry)) as longitude,
    st_y(st_pointonsurface(geometry)) as latitude
from areas
