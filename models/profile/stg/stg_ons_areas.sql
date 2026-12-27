{# イングランドとウェールズの LSOA と、名前に使う自治体・地方・国。ons の表をこのデータセットの raw とみなす #}

select
    area_level,
    area_code,
    area_name,
    local_authority_code,
    -- ウェールズには地方が無いので、国を使う
    coalesce(region_code, country_code) as region_code,
    land_area_m2 / 1e6 as area_km2,
    geometry
from ons.geography.areas
where area_level in ('lsoa', 'local_authority', 'region', 'country')
