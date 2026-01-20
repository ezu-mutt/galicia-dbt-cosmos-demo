{{ config(tags=["data"]) }}

with base as (
    select
        p.id,
        p.purchased_at,
        p.returned_at,
        pr.price
    from {{ ref("silver_purchases") }} as p
    inner join {{ ref("silver_products") }} as pr
        on p.product_id = pr.id
    where p.purchased_at is not null and p.returned_at is null
)

select
    extract(year from purchased_at) as purchase_year,
    count(id) as total_orders,
    avg(price) as avg_order_value
from base
group by extract(year from purchased_at)
order by purchase_year
