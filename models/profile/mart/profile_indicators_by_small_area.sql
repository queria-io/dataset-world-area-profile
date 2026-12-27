{# 日本の町丁目・米国の block group・イングランドとウェールズの LSOA の指標。1 行が地域 1 つ #}

select
    a.country_code,
    a.area_code,
    a.region_name,
    coalesce(p.locality_name, a.locality_name) as locality_name,
    a.area_name,
    a.longitude,
    a.latitude,
    a.area_km2,
    a.population::integer as population,
    a.households::integer as households,
    a.population / nullif(a.area_km2, 0) as population_density,
    a.population_under_15::integer as population_under_15,
    a.population_15_64::integer as population_15_64,
    a.population_65_over::integer as population_65_over,
    a.population_75_over::integer as population_75_over,
    {% for kind in ['food', 'grocery', 'shopping', 'education'] -%}
    coalesce(f.{{ kind }}_count, 0)::integer as {{ kind }}_count,
    {% endfor -%}
    round(s.nearest_station_distance_m)::integer as nearest_station_distance_m
from {{ ref('int_areas') }} as a
left join {{ ref('int_places') }} as p using (country_code, area_code)
left join {{ ref('int_facility_counts') }} as f using (country_code, area_code)
left join {{ ref('int_nearest_stations') }} as s using (country_code, area_code)
order by a.country_code, a.area_code
