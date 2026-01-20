{{
    config(
        tags=["data"],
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
        cast(json_extract_scalar(data, '$.data.product_id') as int)
            as product_id,
        cast(json_extract_scalar(data, '$.data.user_id') as int) as user_id,
        cast(
            from_iso8601_timestamp(
                json_extract_scalar(data, '$.data.added_to_cart_at')
            ) as timestamp(6)
        ) as added_to_cart_at,
        cast(
            from_iso8601_timestamp(
                json_extract_scalar(data, '$.data.purchased_at')
            )
            as timestamp(6)
        ) as purchased_at,
        cast(
            from_iso8601_timestamp(
                json_extract_scalar(data, '$.data.returned_at')
            )
            as timestamp(6)
        ) as returned_at,
        cast(
            from_iso8601_timestamp(
                json_extract_scalar(data, '$.data.updated_at')
            )
            as timestamp(6)
        ) as updated_at,
        ingested_at,
        cast(now() as timestamp(6)) as processed_at,
        created_at,
        -- silver partition col
        date_format(cast(created_at as timestamp(6)), '%Y') as _p_created_at
    from {{ ref("bronze_purchases") }}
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
    product_id,
    user_id,
    added_to_cart_at,
    purchased_at,
    returned_at,
    updated_at,
    ingested_at,
    processed_at,
    created_at,
    _p_created_at
from deduplicated_data
