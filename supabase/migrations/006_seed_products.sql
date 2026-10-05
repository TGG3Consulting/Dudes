-- Seed Morgan's Pomade products (5 per category)
-- Prices converted from GBP at ~490 AMD/£

do $$
declare
  cat_hair     uuid;
  cat_beard    uuid;
  cat_styling  uuid;
  cat_access   uuid;
begin
  select id into cat_hair    from product_categories where name = 'Уход за волосами'      limit 1;
  select id into cat_beard   from product_categories where name = 'Уход за бородой'       limit 1;
  select id into cat_styling from product_categories where name = 'Средства для укладки'  limit 1;
  select id into cat_access  from product_categories where name = 'Аксессуары'            limit 1;

  -- ─── Уход за волосами ────────────────────────────────────────────────────────
  insert into products (category_id, name, description, price, images, stock) values

  (cat_hair,
   'Bay Rum Shampoo 250ml',
   'Освежающий шампунь с ароматом Bay Rum. Глубоко очищает волосы и кожу головы, придаёт объём и блеск. Формула обогащена натуральными экстрактами.',
   3900, ARRAY['https://morganspomade.co.uk/wp-content/uploads/bay-rum-shampoo-250ml.jpg'], 30),

  (cat_hair,
   'Cooling Menthol Shampoo 250ml',
   'Охлаждающий шампунь с ментолом. Тонизирует кожу головы, снимает раздражение и придаёт ощущение свежести. Подходит для ежедневного использования.',
   4400, ARRAY['https://morganspomade.co.uk/wp-content/uploads/cooling-menthol-shampoo-250ml-v.jpg'], 25),

  (cat_hair,
   'Revitalising Keratin Shampoo 250ml',
   'Восстанавливающий кератиновый шампунь с ароматом бразильского апельсина. Укрепляет структуру волоса, восстанавливает повреждённые волосы, придаёт шелковистость.',
   4400, ARRAY['https://morganspomade.co.uk/wp-content/uploads/Revitalising-Keratin-Shampoo-250ml-600x600-1.jpg'], 20),

  (cat_hair,
   'Cooling Hair Tonic – Menthol 250ml',
   'Охлаждающий тоник для волос с ментолом. Укрепляет волосяные луковицы, стимулирует рост волос, устраняет перхоть. Классический продукт барбершопа.',
   5400, ARRAY['https://morganspomade.co.uk/wp-content/uploads/Cooling-Hair-Tonic-250ml-vg.jpg'], 20),

  (cat_hair,
   'Grooming Hair Tonic – Bay Rum 250ml',
   'Классический тоник для укладки с ароматом Bay Rum. Придаёт волосам блеск, облегчает расчёсывание и укладку. Аромат вдохновлён традициями классических барбершопов.',
   5400, ARRAY['https://morganspomade.co.uk/wp-content/uploads/Grooming-Hair-Tonic-vg.jpg'], 20),

  -- ─── Уход за бородой ─────────────────────────────────────────────────────────
  (cat_beard,
   'Beard Oil – Bay Rum 50ml',
   'Масло для бороды с ароматом Bay Rum. Смягчает жёсткие волоски, увлажняет кожу под бородой, устраняет зуд. Придаёт бороде ухоженный вид и стойкий мужской аромат.',
   8800, ARRAY['https://morganspomade.co.uk/wp-content/uploads/BR-OIL-600x600-1.jpg'], 15),

  (cat_beard,
   'Beard Oil – Brazilian Orange 50ml',
   'Масло для бороды с ароматом бразильского апельсина. Питает и смягчает бороду, придаёт ей блеск. Лёгкая цитрусовая нотка делает аромат свежим и ненавязчивым.',
   8100, ARRAY['https://morganspomade.co.uk/wp-content/uploads/Beard-Oil-Brazilian-Orange-1.jpg'], 15),

  (cat_beard,
   'Beard Oil – Oudh & Amber 50ml',
   'Масло для бороды с восточным ароматом уда и янтаря. Питает волоски бороды, делает их мягкими и послушными. Богатый и стойкий аромат, идеальный для вечера.',
   8100, ARRAY['https://morganspomade.co.uk/wp-content/uploads/Oudh-Amber-Beard-Oil-50ml-vg.jpg'], 12),

  (cat_beard,
   'Original Beard Oil 50ml',
   'Оригинальное масло для бороды Morgan''s с ароматом индийской мяты, мандарина и чайного дерева. Классическая формула для ухоженной и мягкой бороды.',
   8100, ARRAY['https://morganspomade.co.uk/wp-content/uploads/Photoroom_20260909_144116-1.jpg'], 10),

  (cat_beard,
   'Luxury Beard Cream 50ml',
   'Люксовый крем для бороды. Интенсивно увлажняет и питает кожу и волоски бороды, придавая ей мягкость и ухоженный вид. Без жирного блеска.',
   9400, ARRAY['https://morganspomade.co.uk/wp-content/uploads/Luxury-Beard-Cream-50ml-500x500-2.jpg'], 10),

  -- ─── Средства для укладки ────────────────────────────────────────────────────
  (cat_styling,
   'Matt Paste 120ml',
   'Матовая паста для укладки Morgan''s. Обеспечивает гибкую фиксацию без блеска. Идеальна для создания небрежных и естественных причёсок. Легко смывается.',
   5900, ARRAY['https://morganspomade.co.uk/wp-content/uploads/Photoroom_20260714_104659-4.jpg'], 25),

  (cat_styling,
   'Texture Clay 100g',
   'Текстурирующая глина для волос с матовым эффектом. Придаёт волосам текстуру и объём, создаёт эффект взъерошенности. Сильная фиксация, матовый финиш.',
   5900, ARRAY['https://morganspomade.co.uk/wp-content/uploads/Photoroom_20260714_105716-4.jpg'], 20),

  (cat_styling,
   'Matt Clay 120ml',
   'Матовая глина для укладки. Обеспечивает средне-сильную фиксацию, придаёт волосам объём и текстуру без блеска. Подходит для любого типа волос.',
   5900, ARRAY['https://morganspomade.co.uk/wp-content/uploads/Matt-Clay-120ml-1.jpg'], 20),

  (cat_styling,
   'Bay Rum Matt Pomade 100g',
   'Матовая помада Bay Rum с лёгким блеском. Обеспечивает сильную фиксацию с ароматом классического Bay Rum. Создаёт чёткие линии и держит форму весь день.',
   6400, ARRAY['https://morganspomade.co.uk/wp-content/uploads/Matt-Pomade-Bay-Rum-100g-600x600-1.jpg'], 18),

  (cat_styling,
   'Oudh & Amber Firm Hold Pomade 100g',
   'Помада с сильной фиксацией и восточным ароматом уда и янтаря. Придаёт волосам гладкость и блеск, обеспечивает контроль в течение всего дня.',
   5900, ARRAY['https://morganspomade.co.uk/wp-content/uploads/21-Oudh-Amber-Firm-Hold-Pomade-100g-white-600x600-2-scaled.jpg'], 15),

  -- ─── Аксессуары ──────────────────────────────────────────────────────────────
  (cat_access,
   'Large Beard Brush',
   'Большая щётка для бороды с натуральной щетиной кабана. Расчёсывает бороду, равномерно распределяет масла и крем, придаёт бороде аккуратный ухоженный вид.',
   7400, ARRAY['https://morganspomade.co.uk/wp-content/uploads/Beard-Brush-large.png'], 15),

  (cat_access,
   'Small Beard Brush',
   'Компактная щётка для бороды. Удобна для домашнего и дорожного использования. Натуральная щетина аккуратно расчёсывает бороду и усы.',
   4700, ARRAY['https://morganspomade.co.uk/wp-content/uploads/Beard-Brush-small.png'], 20),

  (cat_access,
   'Foldable Beard Comb – Small',
   'Складная расчёска для бороды и усов. Компактный размер идеален для ношения в кармане. Изготовлена из высококачественного пластика, не электризует волоски.',
   2990, ARRAY['https://morganspomade.co.uk/wp-content/uploads/Photoroom_20260527_100259.jpg'], 35),

  (cat_access,
   'Moustache Comb – Amber',
   'Янтарная расчёска для усов Morgan''s. Классический аксессуар барбершопа. Тонкие зубья идеально подходят для укладки усов и коротких бород.',
   2990, ARRAY['https://morganspomade.co.uk/wp-content/uploads/Moustache-Comb-600x600-1-scaled.jpg'], 30),

  (cat_access,
   'Three Way Styling Comb',
   'Трёхсторонняя расчёска для укладки волос. Имеет три типа зубьев: редкие, средние и частые. Универсальный инструмент для любого типа волос и укладки.',
   3200, ARRAY['https://morganspomade.co.uk/wp-content/uploads/Alfro-Comb-2023-600x600-1.jpg'], 25);

end $$;
