-- Borrador de pruebas; requiere roles-draft.sql. No ejecutar en producción.
begin;
create policy admin_requests_read on public.sl_role_requests for select to authenticated
using (exists(select 1 from public.santa_laura_mi_perfil() p where p.cargo='administrador'));
create table public.sl_role_review_log (
 id bigint generated always as identity primary key,
 request_id uuid not null references public.sl_role_requests(id),
 actor uuid not null references auth.users(id),
 old_status text not null,
 new_status text not null,
 created_at timestamptz not null default now()
);
alter table public.sl_role_review_log enable row level security;
revoke all on public.sl_role_review_log from public, anon, authenticated;
grant select on public.sl_role_review_log to authenticated;
create policy admin_review_log_read on public.sl_role_review_log for select to authenticated
using (exists(select 1 from public.santa_laura_mi_perfil() p where p.cargo='administrador'));
-- Existing verified Google administrator predicate, not user-editable metadata.
create function public.sl_review_role_request(p_id uuid,p_status text)
returns void language plpgsql security definer set search_path='' as $$
declare previous text; requested text;
begin
 if auth.uid() is null or not exists(select 1 from public.santa_laura_mi_perfil() p where p.cargo='administrador') then
 raise exception 'Acceso restringido' using errcode='42501'; end if;
 select status,requested_role into previous,requested from public.sl_role_requests where id=p_id for update;
 if not found then raise exception 'Solicitud inexistente'; end if;
 if requested <> 'apoderado' then raise exception 'Usar flujo vigente de Secretaría'; end if;
 if not coalesce((previous='pending' and p_status in ('approved','rejected')) or (previous='approved' and p_status='revoked'),false) then
 raise exception 'Transición inválida'; end if;
 update public.sl_role_requests set status=p_status,reviewed_at=now(),reviewed_by=auth.uid() where id=p_id;
 insert into public.sl_role_review_log(request_id,actor,old_status,new_status) values(p_id,auth.uid(),previous,p_status);
end; $$;
revoke all on function public.sl_review_role_request(uuid,text) from public,anon,authenticated;
grant execute on function public.sl_review_role_request(uuid,text) to authenticated;
-- Approval is a role only, not a verified guardian-child relationship.
-- No child access, notifications or production activation in this draft.
commit;
