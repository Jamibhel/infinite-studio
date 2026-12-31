-- Run AFTER the new code is live. Add your admin email to public.admin_emails first.
begin;

do $$
declare p record;
begin
  for p in select schemaname, tablename, policyname from pg_policies
    where (schemaname = 'public' and tablename in ('bookings','spaces','site_config','gallery_metadata'))
       or (schemaname = 'storage' and tablename = 'objects')
  loop
    execute format('drop policy %I on %I.%I', p.policyname, p.schemaname, p.tablename);
  end loop;
end $$;

-- Anyone may submit a pending booking; only admins can do more
create policy bookings_public_insert on public.bookings for insert to anon, authenticated with check (status = 'pending');
create policy bookings_admin on public.bookings for all to authenticated using (public.is_admin()) with check (public.is_admin());

create policy spaces_read on public.spaces for select using (true);
create policy spaces_admin on public.spaces for all to authenticated using (public.is_admin()) with check (public.is_admin());

create policy site_config_read on public.site_config for select using (true);
create policy site_config_admin on public.site_config for all to authenticated using (public.is_admin()) with check (public.is_admin());

create policy gallery_read on public.gallery_metadata for select using (true);
create policy gallery_admin on public.gallery_metadata for all to authenticated using (public.is_admin()) with check (public.is_admin());

create policy storage_read on storage.objects for select using (bucket_id in ('gallery','space-images'));
create policy storage_admin on storage.objects for all to authenticated
  using (public.is_admin() and bucket_id in ('gallery','space-images'))
  with check (public.is_admin() and bucket_id in ('gallery','space-images'));

commit;
