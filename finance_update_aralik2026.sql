-- =====================================================================
-- DEMİG FİNANS — KASIM SONU / ARALIK 2026 GÜNCELLEMESİ
-- Kaynak: "DEMİG_Hizmet alımı takip" E-Tablosu ("Proje Odenek Aylık toplam giderler",
-- 30.11.2026 ve sonrası hareketler + personel aylık tablosu), 22.12.2026.
-- Tekrar çalıştırmak güvenlidir: aynı tarih + açıklamaya sahip kayıt varsa eklenmez;
-- personel planı değerleri üzerine yazılır (aynı değerler).
-- =====================================================================

with v(entry_date, category, description, vendor, net_amount, other_tax_amount, total_amount, payment_method) as (values
  (date '2026-11-30', 'Yazılım / Abonelik', 'OpenRouter hizmet bedeli (Kasım)', 'OpenRouter', 3463.53, 865.88, 4329.41, 'Ödenek Hesabı'),
  (date '2026-11-30', 'Vergi / Harç', 'OpenRouter hizmet bedeli %20 stopaj ödemesi (Kasım)', 'Vergi Dairesi', 865.88, 0, 865.88, 'Ödenek Hesabı'),
  (date '2026-12-03', 'Diğer', 'Aralık 2026 Teknopark kart basım maliyeti', 'Teknopark', 7800.00, 0, 7800.00, 'Havale/EFT'),
  (date '2026-12-03', 'Personel / Burs', 'Aylık ekip ödemesi (Aralık): Eslem, Akif, Sena Betül, Ahmet Utku, Zeynep, Selim, Abdullatif', 'Ekip (7 kişi)', 125750.00, 0, 125750.00, 'Havale/EFT'),
  (date '2026-12-03', 'Vergi / Harç', 'KDV2 ödemesi (Galata Anket''e aktarıldı; tarih tabloda boş, 03.12 varsayıldı)', 'Vergi Dairesi', 1311.46, 0, 1311.46, 'Ödenek Hesabı')
)
insert into public.finance_entries
  (entry_date, entry_type, category, description, vendor, net_amount, vat_rate, vat_amount, other_tax_amount, total_amount, payment_method)
select v.entry_date, 'gider', v.category, v.description, v.vendor, v.net_amount, 0, 0, v.other_tax_amount, v.total_amount, v.payment_method
from v
where not exists (
  select 1 from public.finance_entries e
  where e.entry_date = v.entry_date and e.description = v.description
);

-- Personel ödeme planı (Eylül–Kasım; tablo kaynaklı)
update public.finance_staff_plan set monthly_amounts = monthly_amounts || '{"2026-11":12950}'::jsonb where person_name = 'Ahmet Akbıyık';
update public.finance_staff_plan set monthly_amounts = monthly_amounts || '{"2026-11":46000}'::jsonb where person_name = 'Selim Yaman';
update public.finance_staff_plan set monthly_amounts = monthly_amounts || '{"2026-11":25900}'::jsonb where person_name = 'Eslem Akbıyık';
update public.finance_staff_plan set monthly_amounts = monthly_amounts || '{"2026-09":12950}'::jsonb where person_name = 'Akif Ezerbolatoğlu';
update public.finance_staff_plan set monthly_amounts = monthly_amounts || '{"2026-11":12950}'::jsonb where person_name = 'Betül Sena Göktaş';
update public.finance_staff_plan set monthly_amounts = monthly_amounts || '{"2026-11":12950}'::jsonb where person_name like 'Zeynep%';
update public.finance_staff_plan set monthly_amounts = monthly_amounts || '{"2026-11":15000}'::jsonb where person_name like 'Abdüllatif%';
