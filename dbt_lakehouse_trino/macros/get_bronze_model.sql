{% macro get_bronze_model(source_table, result_table) %}

    {% set data_interval_start_date = "date '" ~ var("data_interval_start") ~ "'" %}
    {% set data_interval_end_date = "date '" ~ var("data_interval_end") ~ "'" %}

    source as (
        select *, "$path" as source_file
        from {{ source_table }}
        where
            1 = 1
            {% if is_incremental() and data_interval_start and data_interval_end %}
                and cast(concat(_p_year, '-', _p_month, '-', _p_day) as date)
                >= {{ data_interval_start_date }}
                and cast(concat(_p_year, '-', _p_month, '-', _p_day) as date)
                < {{ data_interval_end_date }}
            {% endif %}

    ),

    metadata as (
        select
            cast(json_extract_scalar(data, '$.data.id') as bigint) as id,  -- entity id
            data,
            source_file,
            -- extracted only metadata fields
            {{ castemitted_at_ms_from_json("data", "$.emitted_at") }}
            as ingested_at,
            cast(now() as timestamp(6)) as processed_at,
            {{
                cast_timestamp_from_json("data", "$.data.created_at")
            }} as created_at,
            {{
                cast_timestamp_from_json("data", "$.data.updated_at")
            }} as updated_at
        from source
    ),

    {{ result_table }} as (
        select
            *,
            date_format(updated_at, '%Y-%m-%d') as _p_updated_at  -- bronze partition col
        from metadata
    )

{% endmacro %}
