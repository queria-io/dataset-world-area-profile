{# 英国の鉄道・地下鉄・路面電車の駅。AllThePlaces が運輸省の停留所の一覧（NaPTAN）から取った行だけを使う。
   alltheplaces の表をこのデータセットの raw とみなす #}

select
    country as country_code,
    longitude,
    latitude,
    'station' as kind
from alltheplaces.places.world_places
where spider = 'naptan_gb'
  and category = 'station'
  and longitude is not null
