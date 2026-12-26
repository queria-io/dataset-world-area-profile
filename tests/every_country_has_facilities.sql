-- どの国にも地域と、4 種類の施設がある
select country_code
from (select unnest({{ var('countries') }}) as country_code)
left join {{ ref('profile_indicators_by_small_area') }} using (country_code)
group by country_code
having count(area_code) = 0
    or least(sum(food_count), sum(grocery_count), sum(shopping_count), sum(education_count)) = 0
