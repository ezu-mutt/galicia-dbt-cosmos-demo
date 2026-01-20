{{
    config(
        materialized="view",
        schema=env_var("GOLD_SCHEMA", "gold_iceberg"),
        tags=["end_to_end"]
    )
}}

select
    purchase_year,
    total_orders,
    avg_order_value
from {{ ref("expected_gold_avg_order_value") }}
