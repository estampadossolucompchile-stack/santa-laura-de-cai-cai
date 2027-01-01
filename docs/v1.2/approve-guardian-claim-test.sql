create function sl_private.approve_guardian_claim(p_claim uuid) returns uuid language plpgsql security definer set search_path='' as $$
declare actor uuid:=auth.uid(); c public.sl_invitation_claims%rowtype; inv public.sl_guardian_invitations%rowtype; rid uuid; lid uuid;
begin
if actor is null or not exists(select 1 from sl_private.administrators where user_id=actor and active) then raise exception 'not authorized' using errcode='42501'; end if;
select * into strict c from public.sl_invitation_claims where id=p_claim for update;
select * into strict inv from public.sl_guardian_invitations where id=c.invitation_id for update;
if c.user_id=actor or inv.revoked_at is not null or not exists(select 1 from public.sl_workshop_children where id=inv.child_id and active) then raise exception 'invalid claim'; end if;
select id into rid from public.sl_role_requests where user_id=c.user_id and requested_role='apoderado' and status='approved' for update;
if rid is null then raise exception 'approved guardian role required'; end if;
insert into public.sl_guardian_links(child_id,guardian_id,role_request_id,verified_by) values(inv.child_id,c.user_id,rid,actor) returning id into lid;
insert into public.sl_notifications(user_id,event_key,category,title) values(c.user_id,'guardian-link:'||lid::text,'mandatory','Vínculo familiar aprobado');
return lid;
end $$;
revoke all on function sl_private.approve_guardian_claim(uuid) from public,anon,authenticated;
grant execute on function sl_private.approve_guardian_claim(uuid) to authenticated;
create function public.sl_approve_guardian_claim(p_claim uuid) returns uuid language sql security invoker set search_path='' as $$ select sl_private.approve_guardian_claim(p_claim); $$;
revoke all on function public.sl_approve_guardian_claim(uuid) from public,anon,authenticated;
grant execute on function public.sl_approve_guardian_claim(uuid) to authenticated;