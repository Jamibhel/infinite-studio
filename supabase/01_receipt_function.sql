-- Run BEFORE deploying the new code. Adds a way to fetch one booking by its ID.
create or replace function public.get_booking(booking_id uuid)
returns setof public.bookings
language sql stable security definer set search_path = ''
as $$ select * from public.bookings where id = booking_id $$;

revoke all on function public.get_booking(uuid) from public;
grant execute on function public.get_booking(uuid) to anon, authenticated;
