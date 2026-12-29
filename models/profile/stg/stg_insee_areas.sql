-- 非分割の市町村（Z）だけが、自治体統計と同じ範囲の IRIS。
-- Source : Insee, RP 2023、Etalab 5.3.0、IGN – Insee, Contours… IRIS® 2025（2026-12-29 取得）
select
    'FR' as country_code,
    a.area_code,
    a.region_name,
    a.municipality_name as locality_name,
    a.area_name,
    a.area_m2 / 1e6 as area_km2,
    c.population,
    c.households,
    c.population_under_15,
    c.population_15_64,
    c.population_65_over,
    a.geometry
from insee.geography.areas a
join insee.census.indicators_by_municipality c using (municipality_code)
where a.area_type = 'Z'
