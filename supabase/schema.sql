-- SmartEnergy: tabel catatan konsumsi listrik
-- Jalankan di Supabase Dashboard → SQL Editor

create table if not exists public.energy_logs (
  id              uuid primary key default gen_random_uuid(),
  user_id         uuid not null default auth.uid()
                  references auth.users (id) on delete cascade,
  device_name     text not null check (char_length(device_name) between 1 and 60),
  category        text not null,
  power_watt      numeric(8,2) not null check (power_watt > 0),
  duration_hours  numeric(4,2) not null check (duration_hours > 0 and duration_hours <= 24),
  energy_kwh      numeric(10,3) generated always as (power_watt * duration_hours / 1000) stored,
  recorded_at     date not null default current_date,
  note            text,
  created_at      timestamptz not null default now()
);

create index if not exists energy_logs_user_date_idx
  on public.energy_logs (user_id, recorded_at desc);
