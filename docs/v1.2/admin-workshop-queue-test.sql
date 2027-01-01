create function sl_private.admin_workshop_queue() returns jsonb language plpgsql security definer set search_path='' as $$
begin
if auth.uid() is null or not exists(select 1 from sl_private.administrators where user_id=auth.uid() and active) then raise exception 'not authorized' using errcode='42501'; end if;
return jsonb_build_object('children',coalesce((select jsonb_agg(jsonb_build_object('id',id,'name',display_name) order by display_name) from public.sl_workshop_children where active),'[]'::jsonb),'requests',coalesce((select jsonb_agg(jsonb_build_object('id',id,'user_id',user_id,'status',status)) from public.sl_role_requests where requested_role='apoderado' and status='pending'),'[]'::jsonb),'claims',coalesce((select jsonb_agg(jsonb_build_object('id',c.id,'user_id',c.user_id,'child_id',i.child_id)) from public.sl_invitation_claims c join public.sl_guardian_invitations i on i.id=c.invitation_id where i.revoked_at is null and not exists(select 1 from public.sl_guardian_links l where l.child_id=i.child_id and l.guardian_id=c.user_id)),'[]'::jsonb));
end $$;
revoke all on function sl_private.admin_workshop_queue() from public,anon,authenticated;
grant execute on function sl_private.admin_workshop_queue() to authenticated;
create function public.sl_admin_workshop_queue() returns jsonb language sql security invoker set search_path='' as $$ select sl_private.admin_workshop_queue(); $$;
revoke all on function public.sl_admin_workshop_queue() from public,anon,authenticated;
grant execute on function public.sl_admin_workshop_queue() to authenticated;