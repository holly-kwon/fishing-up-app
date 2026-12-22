-- 회원 탈퇴 (앱 스토어 심사 필수: 앱 안에서 계정을 지울 수 있어야 한다)
-- Supabase 대시보드 > SQL Editor > New query 에 전체를 붙여넣고 Run. 여러 번 실행해도 안전하다.
-- 먼저 schema.sql 이 실행돼 있어야 한다.
--
-- auth.users 한 줄을 지우면, 거기에 걸린 모든 표가 on delete cascade 로 같이 지워진다:
--   profiles, saves → (profiles 에 걸린) global_chat, aquarium_likes, aquarium_comments,
--   chat_blocks, chat_reports(내가 한 신고). 다른 사람이 나를 신고한 기록은 target_user_id 만 비워지고 남는다.
-- 앱에서는 FOnline.deleteAccount() 가 이 함수를 부른다 (설정 > 내 계정 > 회원 탈퇴).

create or replace function public.delete_my_account()
returns void
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  uid uuid := auth.uid();
begin
  if uid is null then
    raise exception '로그인이 필요해요';
  end if;
  delete from auth.users where id = uid;
end;
$$;

revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;
