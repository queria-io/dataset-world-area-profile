{# ACS の B01001 の列を足す式 #}
{% macro sum_columns(numbers) -%}
    {% for number in numbers %}"B01001_{{ '%03d' % number }}E"{{ ' + ' if not loop.last }}{% endfor %}
{%- endmacro %}
