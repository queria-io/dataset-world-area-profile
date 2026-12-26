# ビルドと更新

データセットの概要は [README.md](README.md) にあります。ここにはこのリポジトリでデータセットをビルド・更新する手順を書きます。

```bash
git clone https://github.com/queria-io/dataset-shared.git shared  # 更新は git -C shared pull
uv sync
mkdir -p target && uv run dbt build --profiles-dir ci   # 公開しないビルド。target/world_area_profile.duckdb に作る
uv run python -m unittest discover -s tests
scripts/build.sh                                        # ビルドして Queria に公開する
```

GitHub Actions の Apply が毎月 6 日に、overturemaps（2 日）と area_profile（4 日）の更新の後に作り直します。

## 国を足す

1. `dbt_project.yml` の `countries` に国コードを足す
2. 人口・世帯・境界の表を読む stg を足し、`int_areas.sql` に、ほかの国と同じ列で足す
3. 施設の種類ごとの件数を、その国の公的な件数と比べる。載る割合がほかの国と大きく違う種類は、テーブルの説明に書く

国を足すと標準化の平均と標準偏差が変わるので、すべての地域のベクトルが変わります。
