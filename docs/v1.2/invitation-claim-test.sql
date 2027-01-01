create table public.sl_invitation_claims(id uuid primary key default gen_random_uuid(),invitation_id uuid not null unique references public.sl_guardian_invitations(id),user_id uuid not null references auth.users(id),created_at timestamptz not null default now());
alter table public.sl_invitation_claims enable row level security;
revoke all on public.sl_invitation_claims from public,anon,authenticated;
grant select on public.sl_invitation_claims to authenticated;
create policy own_invitation_claim on public.sl_invitation_claims for select to authenticated using(user_id=(select auth.uid()));
create function sl_private.create_invitation(p_child uuid) returns text language plpgsql security definer set search_path='' as $$
declare actor uuid:=auth.uid(); token text;
begin
if actor is null or not exists(select 1 from sl_private.administrators where user_id=actor and active) then raise exception 'not authorized' using errcode='42501'; end if;
if not exists(select 1 from public.sl_workshop_children where id=p_child and active) then raise exception 'invalid child'; end if;
token:=replace(gen_random_uuid()::text,'-','')||replace(gen_random_uuid()::text,'-','');
insert into public.sl_guardian_invitations(child_id,created_by,token_hash,expires_at) values(p_child,actor,encode(sha256(convert_to(token,'UTF8')),'hex'),now()+interval '48 hours');
return token;
end $$;
revoke all on function sl_private.create_invitation(uuid) from public,anon,authenticated;
grant execute on function sl_private.create_invitation(uuid) to authenticated;
create function public.sl_create_invitation(p_child uuid) returns text language sql security invoker set search_path='' as $$ select sl_private.create_invitation(p_child); $$;
revoke all on function public.sl_create_invitation(uuid) from public,anon,authenticated;
grant execute on function public.sl_create_invitation(uuid) to authenticated;
create function sl_private.claim_invitation(p_token text) returns void language plpgsql security definer set search_path='' as $$
declare actor uuid:=auth.uid(); inv public.sl_guardian_invitations%rowtype;
begin
if actor is null then raise exception 'not authorized' using errcode='42501'; end if;
if p_token is null or p_token !~ '^[a-f0-9]{64}$' then raise exception 'invalid invitation'; end if;
select * into inv from public.sl_guardian_invitations where token_hash=encode(sha256(convert_to(p_token,'UTF8')),'hex') and expires_at>now() and redeemed_at is null and revoked_at is null for update;
if not found then raise exception 'invalid invitation'; end if;
insert into public.sl_invitation_claims(invitation_id,user_id) values(inv.id,actor);
update public.sl_guardian_invitations set redeemed_at=now() where id=inv.id;
end $$;
revoke all on function sl_private.claim_invitation(text) from public,anon,authenticated;
grant execute on function sl_private.claim_invitation(text) to authenticated;
create function public.sl_claim_invitation(p_token text) returns void language sql security invoker set search_path='' as $$ select sl_private.claim_invitation(p_token); $$;
revoke all on function public.sl_claim_invitation(text) from public,anon,authenticated;
grant execute on function public.sl_claim_invitation(text) to authenticated;