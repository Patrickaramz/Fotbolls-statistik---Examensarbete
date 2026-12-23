-- en rad per lag och säsong, för att jämföra hur lagen presterar hemma och borta

with
    fct_matches as (select * from {{ ref('fct_matches') }}),
    dim_team as (select * from {{ ref('dim_team') }}),
    dim_competition as (select * from {{ ref('dim_competition') }}),
    dim_season as (select * from {{ ref('dim_season') }}),

    -- varje match blir två rader, en för hemmalaget och en för bortalaget
    team_matches as (
        select
            competition_id,
            season_id,
            home_team_id as team_id,
            true as is_home,
            home_goals as goals_for,
            away_goals as goals_against,
            home_points as points
        from fct_matches

        union all

        select
            competition_id,
            season_id,
            away_team_id,
            false,
            away_goals,
            home_goals,
            away_points
        from fct_matches
    )

select
    c.competition_code,
    c.competition_name,
    s.season_label,
    s.start_year,
    s.end_date < current_date as is_season_finished,
    t.team_name,
    t.short_name,
    t.tla,
    t.crest_url,
    count_if(m.is_home) as home_matches,
    count_if(not m.is_home) as away_matches,
    sum(iff(m.is_home, m.points, 0)) as home_points,
    sum(iff(m.is_home, 0, m.points)) as away_points,
    round(home_points / nullif(home_matches, 0), 2) as home_points_per_match,
    round(away_points / nullif(away_matches, 0), 2) as away_points_per_match,
    -- positivt värde betyder att laget tar fler poäng per match hemma än borta
    home_points_per_match - away_points_per_match as points_per_match_diff,
    sum(iff(m.is_home, m.goals_for, 0)) as home_goals_for,
    sum(iff(m.is_home, m.goals_against, 0)) as home_goals_against,
    sum(iff(m.is_home, 0, m.goals_for)) as away_goals_for,
    sum(iff(m.is_home, 0, m.goals_against)) as away_goals_against
from team_matches m
join dim_team t on m.team_id = t.team_id
join dim_competition c on m.competition_id = c.competition_id
join dim_season s on m.season_id = s.season_id
group by all