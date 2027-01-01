create table public.sl_profile_grants(id uuid primary key default gen_random_uuid(),user_id uuid not null references auth.users(id),role_key text not null check(role_key in ('admin','directivo','socio','jugador','jugadora','apoderado','entrenador','capitan','encargado')),scope_key text not null,approved_by uuid not null references auth.users(id),approved_at timestamptz not null default now(),revoked_at timestamptz);
create unique index sl_profile_grants_active on public.sl_profile_grants(user_id,role_key,scope_key) where revoked_at is null;
alter table public.sl_profile_grants enable row level security;
revoke all on public.sl_profile_grants from public,anon,authenticated;
grant select on public.sl_profile_grants to authenticated;
create policy own_active_profiles on public.sl_profile_grants for select to authenticated using(user_id=(select auth.uid()) and revoked_at is null);
create table sl_private.push_subscriptions(id uuid primary key default gen_random_uuid(),user_id uuid not null references auth.users(id),endpoint text not null unique,p256dh text not null,auth_secret text not null,created_at timestamptz not null default now(),revoked_at timestamptz);
alter table sl_private.push_subscriptions enable row level security;
revoke all on sl_private.push_subscriptions from public,anon,authenticated;