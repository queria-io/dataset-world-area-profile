# 世界の地域カルテ

日本の町丁目と米国の block group について、人口・年齢・世帯・店舗・学校・最寄り駅までの距離を、同じ列と同じ数え方で並べたデータセットです。

| テーブル | 内容 |
| --- | --- |
| `profile.indicators_by_small_area` | 地域ごとの指標、名前、地域の中の点の座標。1 行が日本の町丁目か米国の block group 1 つ |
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

## 読み方

- 人口と世帯は、日本が 2020 年 10 月 1 日の国勢調査、米国が 2020〜2024 年の標本調査（ACS 5 年推計）です。block group の推計は誤差が大きく、誤差の幅は `us_census.acs.b01001` で確認できます
- 町丁目の人口の中央値は約 240 人、block group は約 1,250 人です
- 施設と駅は、どちらの国も Overture Maps の Places を同じ分類で数えます。Overture に載る割合は国や地域、施設の種類によって違うので、施設の数の差には収録の差も入ります
- 閉店したと記録されている施設は数えません。営業しているかの記録が無い施設は数えます
- 米国の市や町の名前は、国勢調査局の place です。place の外の地域は郡の名前です

## 出典と利用条件

Queria の公開データセット area_profile・e_stat・us_census・overturemaps を読んで作ります。

| 原典 | 使うテーブル |
| --- | --- |
| [国勢調査](https://www.e-stat.go.jp/gis)（総務省統計局、令和2年） | `area_profile.profile.indicators_by_small_area`、`e_stat.boundary.small_area_boundaries` |
| U.S. Census Bureau, [American Community Survey 5-Year Estimates, 2020–2024](https://www.census.gov/programs-surveys/acs/data/summary-file.html) | `us_census.acs.b01001`、`us_census.acs.b11001` |
| U.S. Census Bureau, [Cartographic Boundary Files, 2024](https://www.census.gov/geographies/mapping-files/time-series/geo/cartographic-boundary.html) | `us_census.geography.areas` |
| Overture Maps Foundation, [Places](https://docs.overturemaps.org/guides/places/) | `overturemaps.places.world_places` |

- 元データの利用規約に従います
- Overture の Places には Foursquare 由来の記録（Apache License 2.0）が含まれます。Queria は地域ごとの件数と、駅までの距離だけを取り出しています。[NOTICE](https://opensource.foursquare.com/places-notice-txt/) は overturemaps の README にあります
- このデータセットは米国国勢調査局が作成・承認したものではありません

## ライセンス

このリポジトリのコードのライセンスは [FSL-1.1-MIT](LICENSE.md) です。自分や自社のために使う・動かす・直すのは自由で、同じものを他社向けのサービスとして提供することを禁じます。各バージョンは公開から 2 年たつと MIT License になります。データには適用されません。データの利用条件は、出典の説明を確認してください。
