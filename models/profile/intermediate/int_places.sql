{# 米国の block group の点が入る市や町（place）の名前。1 行が block group 1 つ。市や町の外の block group は行が無い #}

select
    a.country_code,
    a.area_code,
    any_value(p.area_names[1] order by p.area_code) as locality_name
from {{ ref('int_areas') }} as a
join (select * from {{ ref('stg_us_census_areas') }} where area_level = 'place') as p
    on st_contains(p.geometry, st_point(a.longitude, a.latitude))
where a.country_code = 'US'
group by a.country_code, a.area_code
