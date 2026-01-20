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
        -- extract all the values, cast and transform
        cast(json_extract_scalar(data, '$.data.name') as varchar) as name,
        cast(json_extract_scalar(data, '$.data.title') as varchar) as title,
        cast(json_extract_scalar(data, '$.data.age') as int) as age,
        cast(json_extract_scalar(data, '$.data.email') as varchar) as email,
        cast(json_extract_scalar(data, '$.data.telephone') as varchar)
            as telephone,
        cast(json_extract_scalar(data, '$.data.gender') as varchar)
            as gender,
        cast(json_extract_scalar(data, '$.data.language') as varchar)
            as language,
        cast(json_extract_scalar(data, '$.data.academic_degree') as varchar)
            as academic_degree,
        cast(json_extract_scalar(data, '$.data.nationality') as varchar)
            as nationality,
        cast(json_extract_scalar(data, '$.data.occupation') as varchar)
            as occupation,
        cast(json_extract_scalar(data, '$.data.height') as double) as height,
        cast(json_extract_scalar(data, '$.data.blood_type') as varchar)
            as blood_type,
        cast(json_extract_scalar(data, '$.data.weight') as int) as weight,
        cast(
            json_extract_scalar(data, '$.data.address.street_number')
            as varchar
        ) as street_number,
        cast(json_extract_scalar(data, '$.data.address.street_name') as varchar)
            as street_name,
        cast(json_extract_scalar(data, '$.data.address.city') as varchar)
            as city,
        cast(json_extract_scalar(data, '$.data.address.state') as varchar)
            as state,
        cast(json_extract_scalar(data, '$.data.address.province') as varchar)
            as province,
        cast(json_extract_scalar(data, '$.data.address.postal_code') as varchar)
            as postal_code,
        cast(json_extract_scalar(data, '$.data.address.country_code') as varchar)
            as country_code,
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
    from {{ ref("bronze_users") }}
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
    name,
    title,
    age,
    email,
    telephone,
    gender,
    language,
    academic_degree,
    nationality,
    occupation,
    height,
    blood_type,
    weight,
    street_number,
    street_name,
    city,
    state,
    province,
    postal_code,
    country_code,
    updated_at,
    ingested_at,
    processed_at,
    created_at,
    _p_created_at
from deduplicated_data
