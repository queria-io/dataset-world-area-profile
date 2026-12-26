-- 日本の町丁目の面積は境界から求めた値なので、0 にならない。丸めた値を使うと 0 になる町丁目がある
select area_code
from {{ ref('profile_indicators_by_small_area') }}
where country_code = 'JP' and area_km2 = 0
