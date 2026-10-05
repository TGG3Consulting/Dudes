-- Admin can read all profiles
CREATE POLICY "admin_all_profiles"
  ON profiles FOR SELECT
  USING (
    EXISTS (SELECT 1 FROM profiles p WHERE p.id = auth.uid() AND p.role = 'admin')
  );

-- Admin can update any profile (bonus_balance, visit_count)
CREATE POLICY "admin_update_profiles"
  ON profiles FOR UPDATE
  USING (
    EXISTS (SELECT 1 FROM profiles p WHERE p.id = auth.uid() AND p.role = 'admin')
  );

-- Admin can see all orders
CREATE POLICY "admin_all_orders"
  ON orders FOR ALL
  USING (
    EXISTS (SELECT 1 FROM profiles p WHERE p.id = auth.uid() AND p.role = 'admin')
  );

-- Admin can see all order_items
CREATE POLICY "admin_all_order_items"
  ON order_items FOR SELECT
  USING (
    EXISTS (SELECT 1 FROM profiles p WHERE p.id = auth.uid() AND p.role = 'admin')
  );

-- Admin can insert bonus transactions for any user
CREATE POLICY "admin_insert_bonus_transactions"
  ON bonus_transactions FOR INSERT
  WITH CHECK (
    EXISTS (SELECT 1 FROM profiles p WHERE p.id = auth.uid() AND p.role = 'admin')
  );

-- Admin can see all bonus transactions
CREATE POLICY "admin_all_bonus_transactions"
  ON bonus_transactions FOR SELECT
  USING (
    EXISTS (SELECT 1 FROM profiles p WHERE p.id = auth.uid() AND p.role = 'admin')
  );
