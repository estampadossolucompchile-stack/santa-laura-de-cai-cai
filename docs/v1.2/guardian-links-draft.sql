-- Borrador aislado. Requiere roles-draft.sql y role-review-draft.sql.
begin;
create table public.sl_workshop_children (
 id uuid primary key default gen_random_uuid(),
 display_name text not null check(length(btrim(display_name)) between 1 and 120),
 active boolean not null default true
);
create table public.sl_guardian_links (
 id uuid primary key default gen_random_uuid(),
 child_id uuid not null references public.sl_workshop_children(id),
 guardian_id uuid not null references auth.users(id),
 role_request_id uuid not null references public.sl_role_requests(id),
 verified_by uuid not null references auth.users(id),
 verified_at timestamptz not null default now(),
 revoked_at timestamptz,
 unique(child_id,guardian_id)
);
alter table public.sl_workshop_children enable row level security;
alter table public.sl_guardian_links enable row level security;
revoke all on public.sl_workshop_children,public.sl_guardian_links from public,anon,authenticated;
grant select on public.sl_workshop_children,public.sl_guardian_links to authenticated;
create policy guardian_own_verified_links on public.sl_guardian_links for select to authenticated using (
 guardian_id=(select auth.uid()) and revoked_at is null and exists (
 select 1 from public.sl_role_requests r where r.id=role_request_id and r.user_id=guardian_id and r.requested_role='apoderado' and r.status='approved'
 ));
create policy guardian_own_children on public.sl_workshop_children for select to authenticated using (
 active and exists(select 1 from public.sl_guardian_links l where l.child_id=sl_workshop_children.id and l.guardian_id=(select auth.uid()) and l.revoked_at is null)
);
-- No client writes. Administrative verification service and immutable audit
-- must be implemented before use. No names or records imported by this script.
commit;
