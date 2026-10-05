-- Add multilingual name columns to product_categories
alter table public.product_categories
  add column if not exists name_ru text not null default '',
  add column if not exists name_hy text not null default '',
  add column if not exists name_en text not null default '';

update public.product_categories
  set name_ru = name
  where name_ru = '';

-- Add multilingual name columns to loyalty_tiers
alter table public.loyalty_tiers
  add column if not exists name_ru text not null default '',
  add column if not exists name_hy text not null default '',
  add column if not exists name_en text not null default '';

update public.loyalty_tiers
  set name_ru = name
  where name_ru = '';
