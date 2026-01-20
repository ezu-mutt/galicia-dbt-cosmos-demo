{% macro castemitted_at_ms(field) -%}
    cast(from_unixtime(cast({{ field }} as bigint) / 1000) as timestamp(6))
{%- endmacro %}

{% macro castemitted_at_ms_from_json(data_field, json_path) -%}
    {{ castemitted_at_ms("json_extract_scalar(" ~ data_field ~ ", '" ~ json_path ~ "')") }}
{%- endmacro %}

{% macro cast_timestamp(field) -%}
    cast(replace({{ field }}, 'T', ' ') as timestamp(6))
{%- endmacro %}

{% macro cast_timestamp_from_json(data_field, json_path) -%}
    {{ cast_timestamp("json_extract_scalar(" ~ data_field ~ ", '" ~ json_path ~ "')") }}
{%- endmacro %}
