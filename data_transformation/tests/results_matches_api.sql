-- resultatet räknas fram från målen, testet kontrollerar att det stämmer med vinnaren i APIet
-- testet är godkänt om frågan inte ger några rader

select
    f.match_api_id,
    f.result,
    s.api_winner
from {{ref('fct_matches')}} f
join {{ ref('src_matches')}} s on f.match_api_id = s.match_api_id
where f.result != case s.api_winner
    when 'HOME_TEAM' then 'H'
    when 'AWAY_TEAM' then 'A'
    when 'DRAW' then 'D'
    else 'saknas'
end