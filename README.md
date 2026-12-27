# 世界の地域カルテ

日本の町丁目、米国の block group、イングランドとウェールズの LSOA について、人口・年齢・世帯・店舗・学校・最寄り駅までの距離を、同じ列と同じ数え方で並べたデータセットです。

| テーブル | 内容 |
| --- | --- |
| `profile.indicators_by_small_area` | 地域ごとの指標、名前、地域の中の点の座標。1 行が 1 地域 |
| `profile.small_area_features` | 指標を標準化して並べたベクトル。ベクトルどうしの距離が小さいほど、指標の組が近い |

## 使い方

千代田区平河町二丁目に指標の組が近い、米国の地域を探す:

```sql
WITH target AS (
    SELECT features FROM world_area_profile.profile.small_area_features
    WHERE country_code = 'JP' AND area_code = '13101008002'
)
SELECT i.region_name, i.locality_name, i.area_name, i.latitude, i.longitude,
       list_distance(f.features, t.features) AS distance
FROM world_area_profile.profile.small_area_features f
JOIN world_area_profile.profile.indicators_by_small_area i USING (country_code, area_code)
CROSS JOIN target t
WHERE f.country_code = 'US'
ORDER BY distance
LIMIT 10;
```

ベクトルの一部だけを使うと、見る点を選べます。`f.features[2:5]` と `t.features[2:5]` は、年齢と世帯の人数だけを比べます。並びは `profile.small_area_features` の説明にあります。

国コードは `JP`・`US`・`GB` です。`GB` にはイングランドとウェールズだけが入っていて、スコットランドと北アイルランドは入っていません。

## 読み方

- 人口と世帯は、日本が 2020 年 10 月 1 日の国勢調査、米国が 2020〜2024 年の標本調査（ACS 5 年推計）です。block group の推計は誤差が大きく、誤差の幅は `us_census.acs.b01001` で確認できます
- イングランドとウェールズは、人口が 2022 年 6 月 30 日の推計、世帯数が 2021 年 3 月 21 日の国勢調査です。世帯数に合わせて、人口も一番近い年を使っています
- 町丁目の人口の中央値は約 240 人、block group は約 1,250 人、LSOA は約 1,620 人です。LSOA は 961 人が最小なので、町丁目より広い範囲をならした値になります
- 施設は、どの国も Overture Maps の Places を同じ分類で数えます。Overture に載る割合は国や地域、施設の種類によって違うので、施設の数の差には収録の差も入ります
- 閉店したと記録されている施設は数えません。営業しているかの記録が無い施設は数えます
- イングランドとウェールズの 40 自治体で食品衛生の公的な一覧（Food Hygiene Rating Scheme）と比べると、飲食店の数は約 1.8 倍、食料品店は約 1.2 倍でした。多い地域と少ない地域の並びはおおむね合います（LSOA ごとの対数の相関は 0.87 と 0.77）
- 駅は、日本と米国が Overture Maps の Places、英国が運輸省の停留所の一覧（NaPTAN）です。Overture の英国の駅には廃止された駅が多く含まれるためです。NaPTAN の駅には路面電車の停留場と保存鉄道の駅も入ります
- 米国の市や町の名前は、国勢調査局の place です。place の外の地域は郡の名前です。イングランドとウェールズは自治体（local authority）の名前です

## 出典と利用条件

Queria の公開データセット area_profile・e_stat・us_census・ons・overturemaps・alltheplaces を読んで作ります。

| 原典 | 使うテーブル |
| --- | --- |
| [国勢調査](https://www.e-stat.go.jp/gis)（総務省統計局、令和2年） | `area_profile.profile.indicators_by_small_area`、`e_stat.boundary.small_area_boundaries` |
| U.S. Census Bureau, [American Community Survey 5-Year Estimates, 2020–2024](https://www.census.gov/programs-surveys/acs/data/summary-file.html) | `us_census.acs.b01001`、`us_census.acs.b11001` |
| U.S. Census Bureau, [Cartographic Boundary Files, 2024](https://www.census.gov/geographies/mapping-files/time-series/geo/cartographic-boundary.html) | `us_census.geography.areas` |
| Office for National Statistics, [Lower layer Super Output Area population estimates](https://www.ons.gov.uk/peoplepopulationandcommunity/populationandmigration/populationestimates/datasets/lowersuperoutputareamidyearpopulationestimates) | `ons.population.residents_by_area_sex_age_annual` |
| Office for National Statistics, [Census 2021 (TS017)](https://www.nomisweb.co.uk/datasets/c2021ts017) | `ons.census.households_by_size` |
| Office for National Statistics, [Open Geography Portal](https://geoportal.statistics.gov.uk/) | `ons.geography.areas` |
| Department for Transport, [National Public Transport Access Nodes (NaPTAN)](https://beta-naptan.dft.gov.uk/)。[AllThePlaces](https://www.alltheplaces.xyz/) が取得したもの | `alltheplaces.places.world_places` |
| Overture Maps Foundation, [Places](https://docs.overturemaps.org/guides/places/) | `overturemaps.places.world_places` |

- 元データの利用規約に従います
- 英国の人口・世帯・境界・駅は [Open Government Licence v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/) です。Contains National Statistics data © Crown copyright and database right 2026. Contains OS data © Crown copyright and database right 2025. Contains public sector information licensed under the Open Government Licence v3.0.
- Overture の Places には Foursquare 由来の記録（Apache License 2.0）が含まれます。Queria は地域ごとの件数と、駅までの距離だけを取り出しています。[NOTICE](https://opensource.foursquare.com/places-notice-txt/) は overturemaps の README にあります
- このデータセットは米国国勢調査局や英国国家統計局が作成・承認したものではありません

## ライセンス

このリポジトリのコードのライセンスは [FSL-1.1-MIT](LICENSE.md) です。自分や自社のために使う・動かす・直すのは自由で、同じものを他社向けのサービスとして提供することを禁じます。各バージョンは公開から 2 年たつと MIT License になります。データには適用されません。データの利用条件は、出典の説明を確認してください。
