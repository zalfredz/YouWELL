-- Phase 11: an admin deletes a participant account from Overview.
-- Same effect as the participant's own Hapus akun: deleting the auth user
-- cascades to profile, progress, history, code, posts, reactions, reports,
-- meals and interventions. The app removes the account's storage photos
-- first. Admin accounts (the allowlist) cannot be deleted this way.
begin;

create or replace function public.admin_delete_youwell_account(p_account uuid)
returns void language plpgsql security definer set search_path = '' as $$
begin
  perform private.youwell_require_admin();
  if p_account = (select auth.uid()) or exists (
    select 1 from auth.users u
    join private.youwell_admins a on a.email = lower(u.email)
    where u.id = p_account
  ) then
    raise exception 'Admin accounts cannot be deleted here' using errcode = '42501';
  end if;
  delete from auth.users where id = p_account;
  if not found then
    raise exception 'No such account' using errcode = 'P0002';
  end if;
end;
$$;
revoke all on function public.admin_delete_youwell_account(uuid) from public, anon, authenticated;
grant execute on function public.admin_delete_youwell_account(uuid) to authenticated;

commit;
