-- DEMIG: Dönem (Midterm) raporu verisi. Supabase SQL Editor'de bir kez çalıştırın.
-- Tek tablo: akışlar (stream), dönem ayarları, yayınlar, işbirlikleri, ekip ek bilgileri, arşiv (snapshot).
create table if not exists public.report_data (
  id         text primary key,
  kind       text not null,               -- stream | period | pub | collab | team | snapshot
  sort       int  not null default 0,
  data       jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  updated_by text
);
create index if not exists report_data_kind_idx on public.report_data (kind, sort);
alter table public.report_data enable row level security;

create or replace function public.demig_is_manager()
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.people p
    where lower(trim(p.email)) = lower(coalesce(auth.jwt() ->> 'email', ''))
      and p.id in ('p1', 'p2')
  );
$$;

drop policy if exists "report_data_read"  on public.report_data;
drop policy if exists "report_data_write" on public.report_data;
create policy "report_data_read"  on public.report_data for select to authenticated using (true);
create policy "report_data_write" on public.report_data for all to authenticated
  using (public.demig_is_manager()) with check (public.demig_is_manager());

-- Ekip üyeleri: rapor katkısı (contrib) ve bölüm taslağı (section) yazabilir.
create or replace function public.demig_is_member()
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.people p
    where lower(trim(p.email)) = lower(coalesce(auth.jwt() ->> 'email', ''))
      and coalesce(p.active, true)
  );
$$;
drop policy if exists "report_data_member_write"  on public.report_data;
drop policy if exists "report_data_member_update" on public.report_data;
drop policy if exists "report_data_member_delete" on public.report_data;
create policy "report_data_member_write" on public.report_data for insert to authenticated
  with check (kind in ('contrib', 'section') and public.demig_is_member());
create policy "report_data_member_update" on public.report_data for update to authenticated
  using (kind in ('contrib', 'section') and public.demig_is_member())
  with check (kind in ('contrib', 'section') and public.demig_is_member());
create policy "report_data_member_delete" on public.report_data for delete to authenticated
  using (kind in ('contrib', 'section') and public.demig_is_member());

-- Tüm ekip üyeleri rapor verisinin tamamını okuyup yazabilir (finans bu tabloda yok).
drop policy if exists "report_data_write"        on public.report_data;
drop policy if exists "report_data_member_write"  on public.report_data;
drop policy if exists "report_data_member_update" on public.report_data;
drop policy if exists "report_data_member_delete" on public.report_data;
create policy "report_data_member_write"  on public.report_data for insert to authenticated with check (public.demig_is_member());
create policy "report_data_member_update" on public.report_data for update to authenticated using (public.demig_is_member()) with check (public.demig_is_member());
create policy "report_data_member_delete" on public.report_data for delete to authenticated using (public.demig_is_member());
