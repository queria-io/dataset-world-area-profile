{# イングランドとウェールズの LSOA ごとの人口（各年 6 月 30 日の推計、性別・年齢別）。ons の表をこのデータセットの raw とみなす。
   世帯数は 2021 年 3 月の国勢調査にしか無いので、人口は一番近い 2022 年を使う。
   新しい年ほど、住宅が建って人口が増えた地域の 1 世帯あたりの人数が実際より大きくなる #}

select
    area_code,
    sum(residents) as population,
    sum(residents) filter (where age_from < 15) as population_under_15,
    sum(residents) filter (where age_from >= 65) as population_65_over,
    sum(residents) filter (where age_from >= 75) as population_75_over
from ons.population.residents_by_area_sex_age_annual
where area_level = 'lsoa'
  and year = 2022
group by area_code
