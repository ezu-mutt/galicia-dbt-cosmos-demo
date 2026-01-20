{{
    config(
        tags=["data", "product"],
        materialized="incremental",
        incremental_strategy="merge",
        unique_key="id",
    )
}}
{% set data_interval_start = var("data_interval_start") %}
{% set data_interval_end = var("data_interval_end") %}

with source_data as (
    select
        id,
        -- extract all the values, cast and transform
        cast(json_extract_scalar(data, '$.data.make') as varchar) as make,
        cast(json_extract_scalar(data, '$.data.model') as varchar) as model,
        cast(json_extract_scalar(data, '$.data.year') as int) as product_year,
        cast(json_extract_scalar(data, '$.data.price') as double) as price,
        cast(from_iso8601_timestamp(json_extract_scalar(data, '$.data.updated_at')) as timestamp(6)) as updated_at,
        ingested_at,
        cast(now() as timestamp(6)) as processed_at,
        created_at,
        -- silver partition col
        date_format(cast(created_at as timestamp(6)), '%Y') as _p_created_at
    from {{ ref("bronze_products") }}
    where
        1 = 1
        {% if is_incremental() %}
            and date(cast(created_at as timestamp(6))) >= date '{{ data_interval_start }}'
            and date(cast(created_at as timestamp(6))) < date '{{ data_interval_end }}'
        {% endif %}
),
deduplicated_data as (
    select *
    from (
        select
            *,
            row_number() over (
                partition by id order by updated_at, processed_at desc
            ) as row_number
        from source_data
    ) as rn
    where rn.row_number = 1
)

select
    id,
    make,
    model,
    product_year,
    price,
    updated_at,
    ingested_at,
    processed_at,
    created_at,
    _p_created_at
from deduplicated_data
