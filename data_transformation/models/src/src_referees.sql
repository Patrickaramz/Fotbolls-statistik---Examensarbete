-- en rad per match och domare, dlt kopplar domaren till matchen via _dlt_parent_id

with stg_match_referees as (select * from {{ source('football', 'stg_match_referees') }}),

stg_matches as (select * from {{ source('football', 'stg_matches') }})

select
    m.id as match_api_id,
    r.id as referee_api_id,
    r.name as referee_name,
    r.nationality,
    r._dlt_list_idx as referee_order
from stg_match_referees r
join stg_matches m on r._dlt_parent_id = m._dlt_id
where m.status = 'FINISHED'
