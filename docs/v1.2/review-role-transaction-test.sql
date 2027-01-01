create function sl_private.review_role(p_id uuid,p_status text) returns void language plpgsql security definer set search_path='' as $$
declare r public.sl_role_requests%rowtype; actor uuid:=auth.uid();
begin
if actor is null or not exists(select 1 from sl_private.administrators a where a.user_id=actor and a.active) then raise exception 'not authorized' using errcode='42501'; end if;
select * into strict r from public.sl_role_requests where id=p_id for update;
if r.user_id=actor or r.requested_role<>'apoderado' or p_status is null or not ((r.status='pending' and p_status in ('approved','rejected')) or (r.status='approved' and p_status='revoked')) then raise exception 'invalid transition'; end if;
update public.sl_role_requests set status=p_status,reviewed_by=actor,reviewed_at=now() where id=p_id;
insert into public.sl_role_review_log(request_id,actor_id,old_status,new_status) values(p_id,actor,r.status,p_status);
if p_status='approved' then insert into public.sl_profile_grants(user_id,role_key,scope_key,approved_by) values(r.user_id,'apoderado','taller',actor); elsif p_status='revoked' then update public.sl_profile_grants set revoked_at=now() where user_id=r.user_id and role_key='apoderado' and scope_key='taller' and revoked_at is null; update public.sl_guardian_links set revoked_at=now() where role_request_id=p_id and revoked_at is null; end if;
insert into public.sl_notifications(user_id,event_key,category,title) values(r.user_id,p_id::text||':'||p_status,'mandatory','Actualización de solicitud de perfil');
end; $$;
revoke all on function sl_private.review_role(uuid,text) from public,anon,authenticated;
grant usage on schema sl_private to authenticated;
grant execute on function sl_private.review_role(uuid,text) to authenticated;
create function public.sl_review_role(p_id uuid,p_status text) returns void language sql security invoker set search_path='' as $$ select sl_private.review_role(p_id,p_status); $$;
revoke all on function public.sl_review_role(uuid,text) from public,anon,authenticated;
grant execute on function public.sl_review_role(uuid,text) to authenticated;