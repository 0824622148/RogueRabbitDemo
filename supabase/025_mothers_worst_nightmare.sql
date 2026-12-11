-- Rouge Rabbit — MOTHER'S WORST NIGHTMARE tee goes live (11 Dec 2026).
-- Client, 11 Dec: new drop, R200 each, and the new highlight of the site.
--   · collection mothers-worst-nightmare: live, featured, first in FEATURED /
--     DROPS (sort_order 0; Frequency moves to 1)
--   · tee R200, brown, unisex S–3XL, 25 per size; sizes, fabric and fit the
--     same as Signal / Beauty in Contrast (all confirmed by the client 11 Dec)
-- Images: public/assets/apparel/mothers-worst-nightmare-*.jpg and
-- public/assets/drops/mothers-worst-nightmare/ (client packshots, 11 Dec).
-- Re-running RESETS stock to 25. After launch, edit stock from /admin/inventory.

-- The collection row (id 7, status hidden) was created on 11 Dec via REST, which
-- can't use the id sequence or write products, so the sequence is caught up
-- first and this file finishes the job (and sets it live).

begin;

select setval('collections_id_seq', (select max(id) from collections));

update collections set sort_order = 1 where slug = 'rouge-track';

insert into collections (slug, name, kind, tagline, hero_title, hero_image, hero_panels,
                         release_date, status, is_featured, sort_order)
values (
  'mothers-worst-nightmare', 'MOTHER''S WORST NIGHTMARE', 'drop',
  'Somebody''s favourite person.',
  'MOTHER''S WORST NIGHTMARE',
  '/assets/drops/mothers-worst-nightmare/art.jpg',
  '[
    {"src": "/assets/drops/mothers-worst-nightmare/front.jpg", "alt": "Mother''s Worst Nightmare brown tee — front, small Rouge Rabbit chest logo", "pos": "center 40%"},
    {"src": "/assets/drops/mothers-worst-nightmare/back.jpg", "alt": "Mother''s Worst Nightmare tee back print — tattooed woman with gold hoops, Somebody''s favourite person.", "pos": "center 45%"}
  ]'::jsonb,
  '2026-12-11', 'live', true, 0
)
on conflict (slug) do update
  set name = excluded.name, kind = excluded.kind, tagline = excluded.tagline,
      hero_title = excluded.hero_title, hero_image = excluded.hero_image,
      hero_panels = excluded.hero_panels, release_date = excluded.release_date,
      status = excluded.status, is_featured = excluded.is_featured, sort_order = excluded.sort_order;

insert into products (name, slug, category, drop_label, price, compare_at_price, badge, media_bg,
                      image_contain, image_fit, collection_id, release_date)
values ('MOTHER''S WORST NIGHTMARE TEE', 'rr-mothers-worst-nightmare-tee', 'APPAREL', 'MOTHER''S WORST NIGHTMARE',
        200.00, null, 'NEW', '#fff', 0.9, 'contain',
        (select id from collections where slug = 'mothers-worst-nightmare'), '2026-12-11')
on conflict (slug) do update
  set name = excluded.name, category = excluded.category, drop_label = excluded.drop_label,
      price = excluded.price, compare_at_price = excluded.compare_at_price, badge = excluded.badge,
      media_bg = excluded.media_bg, image_contain = excluded.image_contain, image_fit = excluded.image_fit,
      collection_id = excluded.collection_id, release_date = excluded.release_date, is_active = true;

insert into colourways (id, product_id, name, hex, sort_order) values
  ('mwn-brn', (select id from products where slug = 'rr-mothers-worst-nightmare-tee'), 'BROWN', '#4A2A22', 1)
on conflict (id) do update
  set product_id = excluded.product_id, name = excluded.name, hex = excluded.hex, sort_order = excluded.sort_order;

delete from product_images where colourway_id = 'mwn-brn';
insert into product_images (colourway_id, view, url) values
  ('mwn-brn', 'FRONT', '/assets/apparel/mothers-worst-nightmare-front.jpg'),
  ('mwn-brn', 'BACK',  '/assets/apparel/mothers-worst-nightmare-back.jpg');

insert into inventory (colourway_id, gender, size_value, in_stock, stock_count, sort_order)
select 'mwn-brn', 'U', sz, true, 25, ord
  from (values ('S', 1), ('M', 2), ('L', 3), ('XL', 4), ('2XL', 5), ('3XL', 6)) as s(sz, ord)
on conflict (colourway_id, gender, size_value) do update
  set stock_count = excluded.stock_count,
      in_stock    = excluded.stock_count > 0,
      sort_order  = excluded.sort_order;

commit;

-- Check: R200, NEW, featured collection, 2 images, 6 sizes.
select p.name, p.price, p.badge, c.slug as collection, c.is_featured, c.sort_order,
       (select count(*) from product_images where colourway_id = 'mwn-brn') as images,
       (select count(*) from inventory where colourway_id = 'mwn-brn') as sizes
  from products p join collections c on c.id = p.collection_id
 where p.slug = 'rr-mothers-worst-nightmare-tee';
