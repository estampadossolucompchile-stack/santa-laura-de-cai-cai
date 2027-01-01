create function sl_private.create_workshop_child(p_name text) returns uuid language plpgsql security definer set search_path='' as $$
declare actor uuid:=auth.uid(); cid uuid;
begin
if actor is null or not exists(select 1 from sl_private.administrators where user_id=actor and active) then raise exception 'not authorized' using errcode='42501'; end if;
insert into public.sl_workshop_children(display_name) values(btrim(p_name)) returning id into cid;
return cid;
end $$;
revoke all on function sl_private.create_workshop_child(text) from public,anon,authenticated;
grant execute on function sl_private.create_workshop_child(text) to authenticated;
create function public.sl_create_workshop_child(p_name text) returns uuid language sql security invoker set search_path='' as $$ select sl_private.create_workshop_child(p_name); $$;
revoke all on function public.sl_create_workshop_child(text) from public,anon,authenticated;
grant execute on function public.sl_create_workshop_child(text) to authenticated;