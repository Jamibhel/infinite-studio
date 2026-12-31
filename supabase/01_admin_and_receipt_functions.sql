-- Run BEFORE deploying the new code.
-- Admin emails live only in the database. Add one with:
--   insert into public.admin_emails values ('you@example.com');
create table if not exists public.admin_emails (email text primary key);
alter table public.admin_emails enable row level security;  -- no policies: not readable through the API

create or replace function public.is_admin()
returns boolean
language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1 from auth.users u join public.admin_emails a on lower(a.email) = lower(u.email)
    where u.id = auth.uid() and u.email_confirmed_at is not null
  )
$$;

create or replace function public.get_booking(booking_id uuid)
returns setof public.bookings
language sql stable security definer set search_path = ''
as $$ select * from public.bookings where id = booking_id $$;

revoke all on function public.get_booking(uuid) from public;
grant execute on function public.get_booking(uuid) to anon, authenticated;
