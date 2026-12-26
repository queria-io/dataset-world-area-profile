{# 地域の境界の中にある施設の数。1 行が地域 1 つ。施設の無い地域は行が無い。国ごとに結合して、境界の索引を小さくする #}

{% for country in var('countries') %}
select
    a.country_code,
    a.area_code,
    {% for kind in ['food', 'grocery', 'shopping', 'education'] -%}
    count(*) filter (f.kind = '{{ kind }}') as {{ kind }}_count{{ ',' if not loop.last }}
    {% endfor %}
from (select * from {{ ref('int_facilities') }} where country_code = '{{ country }}' and kind != 'station') as f
join (select * from {{ ref('int_areas') }} where country_code = '{{ country }}') as a
    on st_contains(a.geometry, st_point(f.longitude, f.latitude))
group by a.country_code, a.area_code
{{ 'union all' if not loop.last }}
{% endfor %}
