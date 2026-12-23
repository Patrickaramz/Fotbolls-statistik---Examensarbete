-- marten ska innehålla lika många matcher som faktatabellen, ingen match får försvinna eller räknas dubbelt
-- testet är godkänt om frågan inte ger några rader

with
    fct as (select count (*) as matches from {{ ref('fct_matches')}}),
    mart as (select sum(matches) as matches from {{ ref('mart_home_advantage')}})

select
    fct.matches as fct_matches,
    mart.matches as mart_matches
from fct   
cross join mart
where fct.matches != mart.matches