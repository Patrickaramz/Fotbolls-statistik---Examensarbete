-- en rad per liga och säsong, för att jämföra hemmafördelen mellan ligor och över tid

with
    fct_matches as (select * from {{ ref('fct_matches')}}),
    dim_competition as (select * from {{ ref('dim_competition')}}),
    dim_season as (select * from {{ ref('dim_season')}})

select
    c.competition_code,
    c.competition_name,
    c.country,
    s.season_label,
    s.start_year,
    -- pågående säsong ska inte jämföras rakt av med hela säsonger
    s.end_date < current_date as is_season_finished,
    count(*) as matches,
    count_if(f.result = 'H') as home_wins,
    count_if(f.result = 'D') as draws,
    count_if(f.result = 'A') as away_wins,
    round(100 * home_wins / matches, 1) as home_win_pct,
    round(100 * draws / matches, 1) as draw_pct,
    round(100 * away_wins / matches, 1) as away_win_pct,
    round(avg(f.home_goals), 2) as home_goals_per_match,
    round(avg(f.away_goals), 2) as away_goals_per_match,
    round(avg(f.home_points), 2) as home_points_per_match,
    round(avg(f.away_points), 2) as away_points_per_match
from fct_matches f
join dim_competition c on f.competition_id = c.competition_id
join dim_season s on f.season_id = s.season_id
group by all