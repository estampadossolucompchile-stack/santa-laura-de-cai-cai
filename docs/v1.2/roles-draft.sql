-- BORRADOR para entorno de pruebas. No ejecutar en producción.
begin;
create table public.sl_role_requests (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 requested_role text not null check (requested_role in ('apoderado','socio','jugador')),
 status text not null default 'pending' check (status in ('pending','approved','rejected','revoked')),
 created_at timestamptz not null default now(),
 reviewed_at timestamptz,
 reviewed_by uuid references auth.users(id),
 check ((status='pending' and reviewed_at is null and reviewed_by is null) or (status<>'pending' and reviewed_at is not null and reviewed_by is not null))
);
create unique index sl_role_requests_active on public.sl_role_requests(user_id,requested_role) where status in ('pending','approved');
alter table public.sl_role_requests enable row level security;
revoke all on public.sl_role_requests from public, anon, authenticated;
grant select on public.sl_role_requests to authenticated;
grant insert(user_id,requested_role) on public.sl_role_requests to authenticated;
create policy own_requests_read on public.sl_role_requests for select to authenticated using ((select auth.uid())=user_id);
create policy own_requests_create on public.sl_role_requests for insert to authenticated with check ((select auth.uid())=user_id and status='pending' and reviewed_by is null and reviewed_at is null);
-- No client update/delete grants. Approval service must be implemented and tested
-- against verified existing administrator authorization before enabling requests.
-- Approval of apoderado alone must never grant access to a child's records.
-- Socio/jugador requests must reconcile with existing sl_solicitudes workflow.
commit;
