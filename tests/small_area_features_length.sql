-- ベクトルはどの行も 10 個の有限の数
select country_code, area_code
from {{ ref('profile_small_area_features') }}
where len(features) != 10
    or len(list_filter(features, lambda x: x is null or not isfinite(x))) > 0
