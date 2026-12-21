-- alla lag finns både som hemma och bortalag, union lägger ihopdom

with src_matches as (select * from {{ ref('src_matches')}}),

teams as (
    select
        home_team_api_id as team_api_id,
        home_team_name as team_name,
        home_team_short_name as short_name,
        home_team_tla as tla,
        home_team_crest_url as crest_url,
        kickoff_utc
    from src_matches

    union all

    select
        away_team_api_id,
        away_team_name,
        away_team_short_name,
        away_team_tla,
        away_team_crest_url,
        kickoff_utc
    from src_matches
)

select
    {{ dbt_utils.generate_surrogate_key(['team_api_id']) }} as team_id,
    team_api_id,
    team_name,
    short_name,
    tla,
    crest_url
from teams

-- en rad per lag, uppgifterna från senaste matchen
qualify row_number() over (partition by team_api_id order by kickoff_utc desc) = 1