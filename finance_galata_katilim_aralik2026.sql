-- =====================================================================
-- DEMİG FİNANS — KATILIM HESABI EKSTRESİ (22.12.2026) + GALATA ALACAKLARI
-- Kaynak: Vakıf Katılım "Demig katılım" (1538784-1000) hesap hareketleri
-- ve "DEMİG_Hizmet alımı takip" e-tablosu. Tekrar çalıştırmak güvenlidir.
-- =====================================================================

-- A) Katılım hesabı: ekstredeki çıkışlar (virman) ve güncel bakiye
update public.finance_participation_entries
   set entry_date = date '2026-11-03', note = 'Ekstre: 03.11.2026 virman (ref A00WZ) – aylık maaş ve Teknopark ödemesi'
 where entry_type = 'cekim' and amount = 158750 and entry_date = date '2026-11-05';

with v(entry_date, entry_type, amount, note) as (values
  (date '2026-10-09', 'cekim',  7600.00, 'Ekstre: virman (ref A016W) – 1538784-2 hesabına'),
  (date '2026-10-09', 'cekim',  3000.00, 'Ekstre: virman (ref A015O) – 1538784-2 hesabına'),
  (date '2026-10-09', 'cekim',  4000.00, 'Ekstre: virman (ref A015N) – 1538784-2 hesabına'),
  (date '2026-11-09', 'cekim',  2700.00, 'Ekstre: virman (ref A00JQ) – 1538784-1 hesabına'),
  (date '2026-12-03', 'cekim', 130000.00, 'Ekstre: virman (ref A0001) – 1538784-2 hesabına'),
  (date '2026-12-03', 'cekim',   8000.00, 'Ekstre: virman (ref A00OW) – 1538784-2 hesabına'),
  (date '2026-12-10', 'cekim',  10000.00, 'Ekstre: virman (ref A00W6) – 1538784-2 hesabına'),
  (date '2026-12-22', 'bakiye_bildirimi', 569611.48, 'Ekstre: 22.12.2026 güncel bakiye (kar payı ve vergi dahil)')
)
insert into public.finance_participation_entries (entry_date, entry_type, amount, account_name, note)
select v.entry_date, v.entry_type, v.amount, 'Vakıf Katılım', v.note
from v
where not exists (
  select 1 from public.finance_participation_entries e
  where e.entry_date = v.entry_date and e.entry_type = v.entry_type and e.amount = v.amount
);

-- B) Galata Anket alacakları
create table if not exists public.finance_galata_receivables (
  id          uuid primary key default gen_random_uuid(),
  kind        text not null check (kind in ('vergi','diger')),
  sort_order  int  not null default 0,
  date_label  text,
  item        text not null,
  base_amount numeric,
  tax_type    text,
  amount      numeric not null,
  status      text not null default 'alacak' check (status in ('alacak','alindi','odendi')),
  note        text,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
alter table public.finance_galata_receivables enable row level security;
drop policy if exists finance_galata_receivables_admin_all on public.finance_galata_receivables;
create policy finance_galata_receivables_admin_all on public.finance_galata_receivables
  for all using (finance_role() is not null) with check (finance_role() is not null);

insert into public.finance_galata_receivables (kind, sort_order, date_label, item, base_amount, tax_type, amount, status, note)
select * from (values
  ('vergi',  1, '27.03.2026', 'Sabancı ödemesi (Banka Transferi)', 1277500::numeric, 'Galata vergi %12,5', 159687.50::numeric, 'alacak', 'Tabloda J2'),
  ('vergi',  2, '17.04.2026', 'Marmara Üni / ADEP faturası', 892000, 'Galata vergi %12,5', 111500, 'alacak', 'Tabloda X2'),
  ('vergi',  3, '22.07.2026', 'Vakıf Katılım – Marmara ödemesi (AC:AO bloğu)', 800000, 'Galata vergi %12,5', 100000, 'alacak', 'Marmara kalemiyle aynı ödeme değilse mükerrer değildir – doğrulayın'),
  ('vergi',  4, '25.08.2026', 'openrouter (Haziran harcaması)', 7645.05, 'KDV %20', 1529.00, 'alindi', 'Galata''ya aktarıldı'),
  ('vergi',  5, '25.08.2026', 'Claude yıllık abonelik', 9437, 'KDV %20', 1887.40, 'alindi', 'Galata''ya aktarıldı'),
  ('vergi',  6, '20.08.2026', 'Annotator ödemesi (Temmuz)', 120000, 'Stopaj %10', 12000, 'alindi', 'Galata''ya aktarıldı'),
  ('vergi',  7, '25.06.2026', 'Avukat hizmet alımı (Mayıs)', 20000, 'Stopaj %20', 4000, 'odendi', 'Demig tarafından ödendi; Proje Odenek sayfasında -500 görünüyor, doğrulayın'),
  ('vergi',  8, '15.09.2026', 'openrouter (Eylül)', 1553.89, 'KDV %20', 310.52, 'alindi', 'Galata''ya aktarıldı'),
  ('vergi',  9, '04.10.2026', 'openrouter (Ekim)', 642.56, 'KDV %20', 128.51, 'alindi', 'Galata''ya aktarıldı'),
  ('vergi', 10, '30.11.2026', 'openrouter (Kasım)', 4329.41, 'KDV %20', 865.88, 'alindi', 'Galata''ya aktarıldı'),
  ('vergi', 11, 'Aralık 2026', 'KDV2', null, 'KDV', 1311.46, 'alindi', 'Galata''ya aktarıldı'),
  ('diger', 21, '31.03.2026', 'Galata Anket''in önceden yaptığı harcamalar (personel + ek maliyet)', null, 'Hizmet bedeli / borç', 159061.38, 'alindi', 'Galata''ya geçiş yapıldı'),
  ('diger', 22, '20.08.2026', 'openrouter (Haziran)', null, 'Ana kalem', 7645.05, 'alindi', 'Galata''ya aktarıldı'),
  ('diger', 23, '20.08.2026', 'Claude yıllık abonelik', null, 'Ana kalem', 9437.00, 'alindi', 'Galata''ya aktarıldı'),
  ('diger', 24, '15.09.2026', 'openrouter (Eylül)', null, 'Ana kalem', 1553.89, 'alindi', 'Galata''ya aktarıldı'),
  ('diger', 25, '04.10.2026', 'openrouter (Ekim)', null, 'Ana kalem', 642.56, 'alindi', 'Galata''ya aktarıldı'),
  ('diger', 26, '30.11.2026', 'openrouter (Kasım)', null, 'Ana kalem', 4329.41, 'alindi', 'Galata''ya aktarıldı'),
  ('diger', 27, 'Kasım 2026', 'GLT alacağı (Eylül ödeneğinden)', null, 'Alacak', 8475.00, 'alacak', 'glt = 8.475 TL alacak; 25.200 − 8.475 = 16.725 Tahir Hoca''ya')
) as t(kind, sort_order, date_label, item, base_amount, tax_type, amount, status, note)
where not exists (select 1 from public.finance_galata_receivables);

-- C) Aralık ekip ödemesi açıklaması: ödeme Aralık'ta yapıldı ama Kasım hakedişidir
update public.finance_entries
   set description = 'Aylık ekip ödemesi (Aralık''ta ödendi = Kasım hakedişi): Eslem, Akif, Sena Betül, Ahmet Utku, Zeynep, Selim, Abdullatif'
 where entry_date = date '2026-12-03' and description like 'Aylık ekip ödemesi (Aralık)%';
