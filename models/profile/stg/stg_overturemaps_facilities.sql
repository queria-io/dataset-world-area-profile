{# 施設と、数えるときの種類。overturemaps の表をこのデータセットの raw とみなす。
   種類は Overture の分類 (basic_category・taxonomy_primary) から決め、どの国にも同じものを使う #}

{% set kinds = {
    'food': [
        'restaurant', 'casual_eatery', 'fast_food_restaurant', 'cafe', 'coffee_shop', 'bar', 'smoothie_juice_bar',
        'non_alcoholic_beverage_venue', 'food_truck_stand',
    ],
    'grocery': [
        'food_and_beverage_store', 'convenience_store', 'grocery_store', 'supermarket', 'farmers_market',
    ],
    'shopping': [
        'shopping', 'shopping_mall', 'department_store', 'discount_store', 'warehouse_club_store', 'specialty_store',
        'fashion_and_apparel_store', 'electronics_store', 'books_music_and_video_store', 'sporting_goods_store',
        'second_hand_store', 'flowers_and_gifts_store', 'hardware_home_and_garden_store', 'personal_care_and_beauty_store',
        'arts_crafts_and_hobby_store', 'pharmacy_and_drug_store', 'toys_and_games_store', 'animal_and_pet_store',
        'office_supply_store', 'musical_instrument_and_pro_audio_store',
    ],
    'education': [
        'education', 'school', 'preschool', 'elementary_school', 'middle_school', 'high_school', 'college_university',
        'specialty_school', 'tutoring_service', 'place_of_learning',
    ],
} %}

select
    country as country_code,
    longitude,
    latitude,
    case
        when basic_category = 'train_station'
            or taxonomy_primary in ('metro_station', 'light_rail_and_subway_station') then 'station'
        {% for kind, categories in kinds.items() -%}
        when basic_category in ('{{ categories | join("', '") }}') then '{{ kind }}'
        {% endfor -%}
    end as kind
from overturemaps.places.world_places
where country in ('{{ var("countries") | join("', '") }}')
  and coalesce(operating_status, '') != 'permanently_closed'
