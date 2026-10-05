-- Add altegio_product_id mapping to products (auto-populated by altegio-sync-products)
alter table public.products add column if not exists altegio_product_id text;
create unique index if not exists products_altegio_product_id_key
  on public.products(altegio_product_id)
  where altegio_product_id is not null;

-- Atomic order creation: stock check + decrement + order insert
create or replace function public.create_shop_order(
  p_user_id uuid,
  p_phone text,
  p_note text,
  p_total numeric,
  p_items jsonb  -- [{product_id, product_name, price, quantity}]
) returns uuid
language plpgsql
security definer
as $$
declare
  v_order_id uuid;
  item jsonb;
  v_stock int;
  v_name text;
begin
  -- Lock rows and verify stock (consistent order by product_id to avoid deadlocks)
  for item in
    select value from jsonb_array_elements(p_items) order by value->>'product_id'
  loop
    select stock, name into v_stock, v_name
    from products
    where id = (item->>'product_id')::uuid
    for update;

    if v_stock is null then
      raise exception 'Товар не найден: %', item->>'product_id';
    end if;

    if v_stock < (item->>'quantity')::int then
      raise exception 'Недостаточно товара "%" в наличии. Доступно: %', v_name, v_stock;
    end if;
  end loop;

  -- Create order
  insert into orders (user_id, phone, note, total, status)
  values (p_user_id, p_phone, nullif(trim(p_note), ''), p_total, 'pending')
  returning id into v_order_id;

  -- Create items and decrement stock
  for item in select value from jsonb_array_elements(p_items)
  loop
    insert into order_items (order_id, product_id, product_name, price, quantity)
    values (
      v_order_id,
      (item->>'product_id')::uuid,
      item->>'product_name',
      (item->>'price')::numeric,
      (item->>'quantity')::int
    );

    update products
    set stock = stock - (item->>'quantity')::int
    where id = (item->>'product_id')::uuid;
  end loop;

  return v_order_id;
end;
$$;
