-- 레벨별 코인 현황 (읽기 전용 조회, 아무것도 바꾸지 않음)
-- Supabase 대시보드 → SQL Editor 에 붙여 넣고 Run. 진주상점 가격·코인 경제 조정용.
-- AI 계정(꼬봉·미피·로드·티니핑·낚시하는김대리·한명회)과 마스터 계정은 뺀다.
with s as (
  select
    (sv.data->>'lv')::int as lv,
    coalesce((sv.data->>'coins')::bigint, 0) as coins,
    coalesce((sv.data->>'pieces')::int, 0) as pieces,
    sv.updated_at
  from public.saves sv
  join public.profiles p on p.id = sv.user_id
  where coalesce(p.is_admin, false) = false
    and p.nickname not in ('꼬봉', '미피', '로드', '티니핑', '낚시하는김대리', '한명회')
    and p.id <> 'f9d9bc25-c719-4316-8a86-52ef5135126f'
)
select
  case
    when lv < 5 then '01~04 초보'
    when lv < 10 then '05~09 냇가'
    when lv < 15 then '10~14 달빛'
    when lv < 20 then '15~19 심해'
    when lv < 25 then '20~24 우주'
    when lv < 30 then '25~29 유령'
    when lv < 35 then '30~34 토이'
    when lv < 40 then '35~39 요리'
    when lv < 45 then '40~44 보석'
    else '45~50 지옥'
  end as 구간,
  count(*) as 사람수,
  round(avg(coins)) as 평균코인,
  percentile_cont(0.5) within group (order by coins)::bigint as 중간코인,
  max(coins) as 최대코인,
  round(avg(pieces), 1) as 평균의상조각,
  count(*) filter (where updated_at > now() - interval '7 days') as 최근7일접속
from s
group by 1
order by 1;
