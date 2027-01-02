{# 地域ごとの、似た地域を探すための指標のベクトル。1 行が地域 1 つ。
   profile.indicators_by_small_area から作る 10 個の指標を ln(1 + x) にし、基準の地域（オランダ以外の国をまとめたもの）の
   平均を 0、標準偏差を 1 にそろえて並べる。国ごとにそろえると、違う国の同じ値が違う数になるので分けない。
   対象は、人口が 50 人以上で、世帯数・面積・年齢別の人口がある地域。
   医療の施設は入れない。Overture に載る割合が国によって大きく違い、施設の多さの差と区別できない #}

{% set features = [
    'population_density',
    'under_15_share',
    'aged_65_over_share',
    'aged_75_over_share',
    'household_size',
    'food_per_1000',
    'grocery_per_1000',
    'shopping_per_1000',
    'education_per_1000',
    'nearest_station_distance_m',
] %}

with indicators as (
    select
        country_code,
        area_code,
        population_density,
        population_under_15 + population_15_64 + population_65_over as population_with_age,
        100.0 * population_under_15 / population_with_age as under_15_share,
        100.0 * population_65_over / population_with_age as aged_65_over_share,
        100.0 * population_75_over / population_with_age as aged_75_over_share,
        population / households as household_size,
        1000.0 * food_count / population as food_per_1000,
        1000.0 * grocery_count / population as grocery_per_1000,
        1000.0 * shopping_count / population as shopping_per_1000,
        1000.0 * education_count / population as education_per_1000,
        nearest_station_distance_m
    from {{ ref('profile_indicators_by_small_area') }}
    where population >= 50
      and households > 0
      and population_density is not null
      and population_under_15 + population_15_64 + population_65_over > 0
),

logged as (
    select
        country_code,
        area_code,
        {% for feature in features -%}
        ln(1 + {{ feature }}) as {{ feature }}{{ "," if not loop.last }}
        {% endfor %}
    from indicators
)

select
    country_code,
    area_code,
    [
        {% for feature in features -%}
        ({{ feature }} - avg({{ feature }}) over ()) / stddev_pop({{ feature }}) over (){{ "," if not loop.last }}
        {% endfor %}
    ]::float[] as features
from logged
{% if 'NL' in var('countries') %}
where country_code != 'NL'

union all

{# 既存の地域と同じ尺度にする。75歳以上は比較対象外。
   4番目はベクトルの長さをそろえるための固定座標で、検索時には双方から除く。 #}
select
    country_code,
    area_code,
    [
        {% for feature in features -%}
        {% if feature == 'aged_75_over_share' -%}
        0.0,
        {% else -%}
        ({{ feature }} - mean_{{ feature }}) / sd_{{ feature }}{{ "," if not loop.last }}
        {% endif -%}
        {% endfor %}
    ]::float[] as features
from logged
cross join (
    select
        {% for feature in features if feature != 'aged_75_over_share' -%}
        avg({{ feature }}) as mean_{{ feature }},
        stddev_pop({{ feature }}) as sd_{{ feature }}{{ "," if not loop.last }}
        {% endfor %}
    from logged
    where country_code != 'NL'
) as baseline
where country_code = 'NL'
{% endif %}
order by country_code, area_code
