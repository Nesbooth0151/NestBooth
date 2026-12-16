-- Tambah resep Extra Strong Coffee Latte dan Strong NESLO.
-- Jalankan SEKALI di Supabase SQL Editor SEBELUM menjual varian baru.

begin;

-- Cup dipotong dari stok seperti bahan baku lain.
insert into public.materials (name, unit, stock, min_stock)
select source.name, source.unit, 0, 0
from (values
  ('Cup Dingin', 'pcs'),
  ('Cup Panas', 'pcs')
) as source(name, unit)
where not exists (
  select 1 from public.materials material
  where lower(trim(material.name)) = lower(source.name)
);

insert into public.product_recipes (product_id, material_id, variant, amount)
select product.id, material.id, recipe.variant, recipe.amount
from (values
  -- Coffee Latte Extra Strong: Rp15.000
  ('Nescafé Caffe Latte', 'Nescafé Ice Roast Sachet', 'Extra Strong Dingin', 4),
  ('Nescafé Caffe Latte', 'Air', 'Extra Strong Dingin', 120),
  ('Nescafé Caffe Latte', 'Creamer', 'Extra Strong Dingin', 50),
  ('Nescafé Caffe Latte', 'Cup Dingin', 'Extra Strong Dingin', 1),
  ('Nescafé Caffe Latte', 'Es', 'Extra Strong Dingin', 160),
  ('Nescafé Caffe Latte', 'Nescafé Ice Roast Sachet', 'Extra Strong Panas', 4),
  ('Nescafé Caffe Latte', 'Air', 'Extra Strong Panas', 120),
  ('Nescafé Caffe Latte', 'Creamer', 'Extra Strong Panas', 50),
  ('Nescafé Caffe Latte', 'Cup Panas', 'Extra Strong Panas', 1),

  -- NESLO Strong: Rp16.000
  ('NESLO', 'Susu Kental Manis', 'Strong', 15),
  ('NESLO', 'Creamer', 'Strong', 10),
  ('NESLO', 'Milo Bubuk', 'Strong', 25),
  ('NESLO', 'Nescafé Ice Roast Sachet', 'Strong', 3),
  ('NESLO', 'Cup Dingin', 'Strong', 1),
  ('NESLO', 'Es', 'Strong', 160),
  ('NESLO', 'Air', 'Strong', 100)
) as recipe(product_name, material_name, variant, amount)
join public.products product on product.name = recipe.product_name and product.is_active = true
join public.materials material on lower(trim(material.name)) = lower(recipe.material_name)
on conflict (product_id, material_id, variant)
do update set amount = excluded.amount;

commit;

select product.name as menu, recipe.variant as varian, material.name as bahan, recipe.amount, material.unit
from public.product_recipes recipe
join public.products product on product.id = recipe.product_id
join public.materials material on material.id = recipe.material_id
where (product.name = 'Nescafé Caffe Latte' and recipe.variant in ('Extra Strong Dingin', 'Extra Strong Panas'))
   or (product.name = 'NESLO' and recipe.variant = 'Strong')
order by product.name, recipe.variant, material.name;
