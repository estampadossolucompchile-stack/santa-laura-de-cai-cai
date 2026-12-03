
alter table public.santa_laura_contenido drop constraint santa_laura_contenido_clave_check;
alter table public.santa_laura_contenido add constraint santa_laura_contenido_clave_check check (clave in ('publicaciones','auspiciadores','calendario','biografia','estatutos','clubes'));
insert into public.santa_laura_contenido(clave,datos) values ('clubes','[]'::jsonb) on conflict (clave) do nothing;
create or replace function public.sl_guardar_escudo(p_equipo integer,p_logo text)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare actuales jsonb; nuevos jsonb;
begin
 if not exists(select 1 from public.santa_laura_mi_perfil() where cargo='administrador') then
  raise exception 'Solo la administración puede modificar escudos' using errcode='42501';
 end if;
 if p_equipo is null or p_equipo<0 or p_equipo>7 then raise exception 'Club inválido'; end if;
 if p_logo is not null and p_logo !~ '^https://lvrmytcylrytclqgrdrv[.]supabase[.]co/storage/v1/object/public/santa-laura-logos/[0-9a-f-]{36}[.](jpg|png|webp)$' then raise exception 'Archivo de escudo inválido'; end if;
 select datos into actuales from public.santa_laura_contenido where clave='clubes' for update;
 if not found then raise exception 'Registro de clubes no disponible'; end if;
 select coalesce(jsonb_agg(item order by orden),'[]'::jsonb) into nuevos from jsonb_array_elements(actuales) with ordinality as x(item,orden) where item->>'equipo' is distinct from p_equipo::text;
 if p_logo is not null then nuevos:=nuevos||jsonb_build_array(jsonb_build_object('equipo',p_equipo,'logo',p_logo)); end if;
 update public.santa_laura_contenido set datos=nuevos where clave='clubes';
 return nuevos;
end;
$$;
revoke all on function public.sl_guardar_escudo(integer,text) from public,anon;
grant execute on function public.sl_guardar_escudo(integer,text) to authenticated;
