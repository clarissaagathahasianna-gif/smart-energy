-- SmartEnergy: Row Level Security
-- Setiap pengguna hanya bisa membaca dan mengubah catatan miliknya sendiri.

alter table public.energy_logs enable row level security;

create policy "Pengguna melihat data sendiri"
  on public.energy_logs for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "Pengguna menambah data sendiri"
  on public.energy_logs for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "Pengguna mengubah data sendiri"
  on public.energy_logs for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "Pengguna menghapus data sendiri"
  on public.energy_logs for delete
  to authenticated
  using ((select auth.uid()) = user_id);
