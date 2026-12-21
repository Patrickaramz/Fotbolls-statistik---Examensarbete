with src_matches as (select * from {{ ref('src_matches') }})

select distinct
    {{ dbt_utils.generate_surrogate_key(['match_date']) }} as date_id,
    match_date,
    year(match_date) as year,
    month(match_date) as month,
    day(match_date) as day,
    dayname(match_date) as day_of_week,
    dayofweekiso(match_date) in (6, 7) as is_weekend
from src_matches