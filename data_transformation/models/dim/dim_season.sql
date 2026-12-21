-- varje liga har egna säsongs id i APIet så det blir en rad per liga och säsong

with src_matches as (select * from {{ref('src_matches')}})

select distinct
    {{ dbt_utils.generate_surrogate_key(['season_api_id']) }} as season_id,
    season_api_id,
    year(season_start_date) || '/' || right(year(season_end_date), 2) as season_label,
    year(season_start_date) as start_year,
    season_start_date as start_date,
    season_end_date as end_date
from src_matches   