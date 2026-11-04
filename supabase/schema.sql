

create extension if not exists "uuid-ossp";

-- ---------- Tabel WISATA ----------
create table if not exists public.wisata (
  id uuid primary key default uuid_generate_v4(),
  nama text not null,
  kategori text not null,           
  deskripsi text,
  lat double precision not null,
  lng double precision not null,
  telepon text,
  lokasi text,                     
  harga text,                       
  jam_buka text,
  foto_url text,
  created_at timestamptz default now()
);

-- ---------- Tabel UMKM ----------
create table if not exists public.umkm (
  id uuid primary key default uuid_generate_v4(),
  nama text not null,
  kategori text not null,          
  deskripsi text,
  lat double precision not null,
  lng double precision not null,
  telepon text,
  lokasi text,
  harga text,
  jam_buka text,
  foto_url text,
  created_at timestamptz default now()
);

-- Index spasial sederhana untuk mempercepat query berbasis bounding box
create index if not exists wisata_lat_lng_idx on public.wisata (lat, lng);
create index if not exists umkm_lat_lng_idx on public.umkm (lat, lng);

-- ---------- Row Level Security ----------
alter table public.wisata enable row level security;
alter table public.umkm enable row level security;

drop policy if exists "Wisata dapat dibaca publik" on public.wisata;
create policy "Wisata dapat dibaca publik"
  on public.wisata for select
  using (true);

drop policy if exists "UMKM dapat dibaca publik" on public.umkm;
create policy "UMKM dapat dibaca publik"
  on public.umkm for select
  using (true);

drop policy if exists "Wisata dapat ditambah oleh admin login" on public.wisata;
create policy "Wisata dapat ditambah oleh admin login"
  on public.wisata for insert
  to authenticated
  with check (true);

drop policy if exists "Wisata dapat diubah oleh admin login" on public.wisata;
create policy "Wisata dapat diubah oleh admin login"
  on public.wisata for update
  to authenticated
  using (true)
  with check (true);

drop policy if exists "Wisata dapat dihapus oleh admin login" on public.wisata;
create policy "Wisata dapat dihapus oleh admin login"
  on public.wisata for delete
  to authenticated
  using (true);

drop policy if exists "UMKM dapat ditambah oleh admin login" on public.umkm;
create policy "UMKM dapat ditambah oleh admin login"
  on public.umkm for insert
  to authenticated
  with check (true);

drop policy if exists "UMKM dapat diubah oleh admin login" on public.umkm;
create policy "UMKM dapat diubah oleh admin login"
  on public.umkm for update
  to authenticated
  using (true)
  with check (true);

drop policy if exists "UMKM dapat dihapus oleh admin login" on public.umkm;
create policy "UMKM dapat dihapus oleh admin login"
  on public.umkm for delete
  to authenticated
  using (true);

-- ---------- Realtime ----------

do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'wisata'
  ) then
    alter publication supabase_realtime add table public.wisata;
  end if;

  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'umkm'
  ) then
    alter publication supabase_realtime add table public.umkm;
  end if;
end $$;

insert into public.wisata (nama, kategori, deskripsi, lat, lng, telepon, lokasi, harga, jam_buka)
values
  ('Puncak Ndeso Kemuning', 'Wisata Alam', 'Gardu pandang bambu dengan panorama perbukitan Sambirejo.', -7.3521, 111.0512, '0812-2345-6701', 'Dusun Kemuning, Desa Sukorejo, Sambirejo, Sragen', 'Rp 5.000 / orang', '06.00 - 18.00 WIB'),
  ('Embung Sukorejo', 'Wisata Air', 'Embung untuk rekreasi keluarga dan spot foto.', -7.3548, 111.0439, '0812-2345-6703', 'Dusun Krajan, Desa Sukorejo, Sambirejo, Sragen', 'Rp 5.000 / orang', '07.00 - 17.00 WIB')
on conflict do nothing;

insert into public.umkm (nama, kategori, deskripsi, lat, lng, telepon, lokasi, harga, jam_buka)
values
  ('Warung Pecel Mbok Jum', 'Kuliner', 'Pecel sayur khas Sragen dengan sambal kacang.', -7.3559, 111.0475, '0812-3456-7801', 'Dusun Krajan, Desa Sukorejo, Sambirejo, Sragen', 'Rp 10.000 - Rp 15.000', '06.00 - 14.00 WIB'),
  ('Kerajinan Bambu Pak Sardi', 'Kerajinan', 'Anyaman bambu dan suvenir khas desa wisata.', -7.3538, 111.0498, '0813-3456-7802', 'Dusun Kemuning, Desa Sukorejo, Sambirejo, Sragen', 'Rp 5.000 - Rp 75.000', '08.00 - 16.00 WIB')
on conflict do nothing;
