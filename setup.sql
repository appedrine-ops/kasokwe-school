-- Run once in Supabase: SQL Editor > New query > paste > Run
create table public.content (key text primary key, value text not null default '');
create table public.admins (user_id uuid primary key references auth.users on delete cascade);
alter table public.content enable row level security;
alter table public.admins enable row level security;

grant select on public.content to anon, authenticated;
grant insert, update on public.content to authenticated;

create function public.is_admin() returns boolean language sql security definer set search_path = '' stable
as $$ select exists (select 1 from public.admins where user_id = auth.uid()) $$;

create policy "public read" on public.content for select using (true);
create policy "admin insert" on public.content for insert to authenticated with check (public.is_admin());
create policy "admin update" on public.content for update to authenticated using (public.is_admin()) with check (public.is_admin());

insert into storage.buckets (id, name, public) values ('media','media',true);
create policy "admin upload" on storage.objects for insert to authenticated with check (bucket_id = 'media' and public.is_admin());

-- AFTER adding your user under Authentication > Users, run this with their email:
-- insert into public.admins select id from auth.users where email = 'admin@example.com';
