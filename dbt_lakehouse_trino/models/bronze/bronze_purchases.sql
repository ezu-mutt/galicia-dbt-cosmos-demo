{{ config(
    tags=["data"],
    incremental_strategy="append"
) 
}}

with
    {{
        get_bronze_model(
            source_table=source("landing", "purchases"), 
            result_table="final"
        )
    }}

select *
from final
