-- en rad per spelad match, resultat och poäng räknas fram från målen

with 
    src_matches as (select * from {{ ref('src_matches')}}),

    -- några matcher har två domare, den första används
    first_referee as (
        select match_api_id, referee_api_id
        from {{ ref('src_referees') }}
        where referee_order = 0
    )

select
   {{ dbt_utils.generate_surrogate_key(['m.match_api_id']) }} as match_id,
    m.match_api_id,
    {{ dbt_utils.generate_surrogate_key(['m.competition_api_id']) }} as competition_id,
    {{ dbt_utils.generate_surrogate_key(['m.season_api_id']) }} as season_id,
    {{ dbt_utils.generate_surrogate_key(['m.match_date']) }} as date_id,
    {{ dbt_utils.generate_surrogate_key(['m.home_team_api_id']) }} as home_team_id,
    {{ dbt_utils.generate_surrogate_key(['m.away_team_api_id']) }} as away_team_id, 
    -- null om matchen saknar domare
    case
        when r.referee_api_id is not null
        then {{ dbt_utils.generate_surrogate_key(['r.referee_api_id']) }}
    end as referee_id,
    m.kickoff_utc,
    m.matchday,
    m.stage,
    m.status,
    m.home_goals,
    m.away_goals,
    m.home_goals_ht,
    m.away_goals_ht,
    case
        when m.home_goals > m.away_goals then 'H'
        when m.home_goals < m.away_goals then 'A'
        else 'D'
    end as result,
    case
        when m.home_goals > m.away_goals then 3
        when m.home_goals = m.away_goals then 1
        else 0
    end as home_points,
    case
        when m.away_goals > m.home_goals then 3
        when m.away_goals = m.home_goals then 1
        else 0
    end as away_points,
    m.last_updated
from src_matches m
left join first_referee r on m.match_api_id = r.match_api_id