-- ============================================================
-- Migration 001: Buat tabel public.products
-- Jalankan manual di Supabase SQL Editor (urutan: 001 -> 002)
-- Port dari skema Room/SQLite lama `reuse_database` (Product.kt)
-- ============================================================

create extension if not exists "pgcrypto";

create table public.products (
    id          uuid primary key default gen_random_uuid(),
    device_id   text        not null,          -- pemilik baris (pengganti "data lokal = milikku")
    name        text        not null,
    category    text        not null,
    price       bigint      not null check (price > 0),
    condition   text        not null,
    description text        not null,
    location    text        not null,
    image_url   text        not null default '',   -- URL https atau nama asset (tanpa upload)
    seller_name text        not null,
    whatsapp    text        not null,
    status      text        not null default 'AVAILABLE'
                check (status in ('AVAILABLE', 'SOLD')),
    created_at  timestamptz not null default now()
);

-- Meniru ORDER BY id DESC pada app lama (terbaru di atas)
create index idx_products_created_at on public.products (created_at desc);
create index idx_products_device_id  on public.products (device_id);
create index idx_products_status     on public.products (status);

alter table public.products enable row level security;

-- Katalog publik: semua perangkat boleh membaca, menambah, mengubah, dan menghapus produk
create policy "Public read access" on public.products
    for select using (true);

create policy "Public insert access" on public.products
    for insert with check (true);

create policy "Public update access" on public.products
    for update using (true);

create policy "Public delete access" on public.products
    for delete using (true);
