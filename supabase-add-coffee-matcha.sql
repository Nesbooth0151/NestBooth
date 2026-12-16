-- Tambah menu Coffee Matcha Rp12.000 dan resep stoknya.
-- Jalankan SEKALI di Supabase SQL Editor sebelum menu dijual.

begin;

-- Pastikan produk aktif dan harga sesuai.
update public.products
set category = 'Minuman', price = 12000, is_active = true
where lower(trim(name)) = 'coffee matcha';

insert into public.products (name, category, price, is_active)
select 'Coffee Matcha', 'Minuman', 12000, true
where not exists (
  select 1 from public.products where lower(trim(name)) = 'coffee matcha'
);

-- Matcha baru dibuat dengan stok awal 0 dan batas minimum bahan gram 300 g.
insert into public.materials (name, unit, stock, min_stock)
select 'Matcha', 'gram', 0, 300
where not exists (
  select 1 from public.materials where lower(trim(name)) = 'matcha'
);

insert into public.product_recipes (product_id, material_id, variant, amount)
select product.id, material.id, '', recipe.amount
from (values
  ('Matcha', 25),
  ('Creamer', 25),
  ('Air', 130),
  ('Nescafé Ice Roast Sachet', 1)
) as recipe(material_name, amount)
join public.products product on lower(trim(product.name)) = 'coffee matcha' and product.is_active = true
join public.materials material on lower(trim(material.name)) = lower(recipe.material_name)
on conflict (product_id, material_id, variant)
do update set amount = excluded.amount;

commit;

-- Verifikasi menu dan resep yang tersimpan.
select product.name as menu, product.price as harga, material.name as bahan, recipe.amount, material.unit
from public.product_recipes recipe
join public.products product on product.id = recipe.product_id
join public.materials material on material.id = recipe.material_id
where lower(trim(product.name)) = 'coffee matcha'
order by material.name;
