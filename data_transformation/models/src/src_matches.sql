-- bara spelade matcher, kommande matcher och matcher som avgjorts vid skrivbordet (AWARDED) tas bort

with stg_matches as (select * from {{source('football', 'stg_matches')}})

select
    id as match_api_id,
    convert_timezone('UTC', utc_date)::timestamp_ntz as kickoff_utc,
    convert_timezone('UTC', utc_date)::date as match_date,
    status,
    matchday,
    stage,
    competition__id as competition_api_id,
    competition__code as competition_code,
    competition__name as competition_name,
    area__name as country,
    season__id as season_api_id,
    season__start_date::date as season_start_date,
    season__end_date::date as season_end_date,
    home_team__id as home_team_api_id,
    home_team__name as home_team_name,
    home_team__short_name as home_team_short_name,
    home_team__tla as home_team_tla,
    home_team__crest as home_team_crest_url,
    away_team__id as away_team_api_id,
    away_team__name as away_team_name,
    away_team__short_name as away_team_short_name,
    away_team__tla as away_team_tla,
    away_team__crest as away_team_crest_url,
    score__full_time__home as home_goals,
    score__full_time__away as away_goals,
    score__half_time__home as home_goals_ht,
    score__half_time__away as away_goals_ht,
    score__winner as api_winner,
    convert_timezone('UTC', last_updated)::timestamp_ntz as last_updated
from stg_matches
where status = 'FINISHED'