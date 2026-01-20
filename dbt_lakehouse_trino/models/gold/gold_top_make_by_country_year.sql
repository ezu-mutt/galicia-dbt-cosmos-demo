{{ config(tags=["data"]) }}

with ranked_makes as (
    select
        u.country_code,
        pr.make,
        extract(year from p.purchased_at) as purchase_year,
        count(p.id) as total_purchases,
        row_number() over (
            partition by extract(year from p.purchased_at), u.country_code
            order by count(p.id) desc
        ) as rank
    from {{ ref("silver_purchases") }} as p
    inner join {{ ref("silver_users") }} as u
        on p.user_id = u.id
    inner join {{ ref("silver_products") }} as pr
        on p.product_id = pr.id
    where p.purchased_at is not null and p.returned_at is null
    group by extract(year from p.purchased_at), u.country_code, pr.make
)

select
    purchase_year,
    make,
    country_code,
    total_purchases
from ranked_makes
where rank = 1 and total_purchases > 1
order by purchase_year, country_code, rank
