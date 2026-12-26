{# 経度・緯度の点を、半径 1 の球の上の座標（x・y・z）にする列 #}
{% macro on_sphere(alias) -%}
    cos(radians({{ alias }}.latitude)) * cos(radians({{ alias }}.longitude)) as x,
    cos(radians({{ alias }}.latitude)) * sin(radians({{ alias }}.longitude)) as y,
    sin(radians({{ alias }}.latitude)) as z
{%- endmacro %}
