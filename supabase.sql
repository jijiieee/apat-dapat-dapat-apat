-- Run this once in Supabase → SQL Editor.
create table if not exists cafes (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  address text,
  lat double precision not null,
  lng double precision not null,
  status text not null default 'visit' check (status in ('visited','visit')),
  visited_at timestamptz,
  created_at timestamptz default now()
);

create table if not exists photos (
  id uuid primary key default gen_random_uuid(),
  cafe_id uuid references cafes(id) on delete cascade,
  url text not null,
  path text,
  created_at timestamptz default now()
);

alter table cafes enable row level security;
alter table photos enable row level security;

-- Let the website (anon key) use the tables. Newer projects need this explicitly.
grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on public.cafes to anon, authenticated;
grant select, insert, update, delete on public.photos to anon, authenticated;

-- Open access: anyone who has the site link and key can read and write.
drop policy if exists "cafes open" on cafes;
drop policy if exists "photos open" on photos;
create policy "cafes open" on cafes for all using (true) with check (true);
create policy "photos open" on photos for all using (true) with check (true);

insert into storage.buckets (id, name, public)
values ('cafe-photos', 'cafe-photos', true)
on conflict (id) do nothing;

drop policy if exists "cafe-photos open" on storage.objects;
create policy "cafe-photos open" on storage.objects for all
using (bucket_id = 'cafe-photos') with check (bucket_id = 'cafe-photos');
