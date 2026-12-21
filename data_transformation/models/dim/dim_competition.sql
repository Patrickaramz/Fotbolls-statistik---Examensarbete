with src_matches as (select * from {{ ref('src_matches')}})

select distinct
    {{ dbt_utils.generate_surrogate_key(['competition_api_id']) }} as competition_id,
    competition_api_id,
    competition_code,
    competition_name,
    country
from src_matches
