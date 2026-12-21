with src_referees as (select * from {{ ref('src_referees') }})

select
    {{ dbt_utils.generate_surrogate_key(['referee_api_id']) }} as referee_id,
    referee_api_id,
    referee_name,
    nationality
from src_referees
-- en rad per domare, en rad där nationaliteten är ifylld
qualify row_number() over (
    partition by referee_api_id
    order by nationality nulls last, match_api_id desc
) = 1