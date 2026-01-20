{{ config(
    tags=["data", "product"],
    incremental_strategy="append"
) 
}}

with
    {{
        get_bronze_model(
            source_table=source("landing", "products"), 
            result_table="final"
        )
    }}

select *
from final
