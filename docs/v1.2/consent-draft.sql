-- Draft only; do not apply to production. Depends on guardian-links-draft.sql.
begin;
create table public.sl_consent_templates (
 id uuid primary key default gen_random_uuid(),
 purpose text not null check (purpose in ('participation','pedagogical','private_photo','institutional_capture','website','facebook','instagram')),
 version integer not null check(version>0),
 body text not null,
 unique(purpose,version)
);
create table public.sl_consent_events (
 id uuid primary key default gen_random_uuid(),
 guardian_link_id uuid not null references public.sl_guardian_links(id),
 template_id uuid not null references public.sl_consent_templates(id),
 decision text not null check(decision in ('grant','deny','revoke')),
 recorded_at timestamptz not null default now(),
 actor_id uuid not null references auth.users(id)
);
create index sl_consent_events_history on public.sl_consent_events(guardian_link_id,template_id,recorded_at desc);
alter table public.sl_consent_templates enable row level security;
alter table public.sl_consent_events enable row level security;
revoke all on public.sl_consent_templates,public.sl_consent_events from public,anon,authenticated;
grant select on public.sl_consent_templates,public.sl_consent_events to authenticated;
create policy sl_consent_template_read on public.sl_consent_templates for select to authenticated using(true);
create policy sl_consent_own_history on public.sl_consent_events for select to authenticated using (
 exists(select 1 from public.sl_guardian_links l where l.id=guardian_link_id and l.guardian_id=(select auth.uid()) and l.revoked_at is null)
);
-- No direct client writes. A reviewed server transaction must validate active
-- guardian authority, current template, channel dependencies, actor and receipt.
-- Publication remains blocked until a separate fail-closed authorization gate exists.
-- No consent templates are seeded until legal wording is approved.
commit;
