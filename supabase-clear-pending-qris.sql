-- Menghapus notifikasi QRIS tertunda yang belum menjadi transaksi penjualan.
-- Aman: tidak menghapus sale_id, transaksi lunas, antrean selesai, atau stok.
-- Jalankan SEKALI di Supabase SQL Editor.

begin;

delete from public.payment_orders
where status = 'pending'
  and sale_id is null;

commit;

-- Hasil harus 0 agar notifikasi QRIS tertunda hilang.
select count(*) as sisa_qris_tertunda
from public.payment_orders
where status = 'pending'
  and sale_id is null;
