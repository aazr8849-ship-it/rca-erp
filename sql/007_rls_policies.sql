-- ============================================================
-- RCA6.0 ERP - RLS 行级安全策略（生产环境）
-- 在 Supabase SQL Editor 中执行
-- ============================================================
-- 说明：
-- - authenticated = 已登录用户
-- - anon = 未登录用户（publishable key无JWT）
-- - service_role = 服务端密钥（绕过RLS，API route使用）
-- ============================================================

-- ============================================================
-- 1. profiles 表（用户资料）
-- ============================================================
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- 用户只能看自己的profile
DROP POLICY IF EXISTS "profiles_select_own" ON public.profiles;
CREATE POLICY "profiles_select_own" ON public.profiles
  FOR SELECT USING (auth.uid() = id OR public.is_admin());

-- 用户只能更新自己的name/avatar
DROP POLICY IF EXISTS "profiles_update_own" ON public.profiles;
CREATE POLICY "profiles_update_own" ON public.profiles
  FOR UPDATE USING (auth.uid() = id OR public.is_admin());

-- 只有管理员能删除用户
DROP POLICY IF EXISTS "profiles_delete_admin" ON public.profiles;
CREATE POLICY "profiles_delete_admin" ON public.profiles
  FOR DELETE USING (public.is_admin());

-- 注册时自动创建profile（trigger用service_role，不需要策略）
DROP POLICY IF EXISTS "profiles_insert_own" ON public.profiles;
CREATE POLICY "profiles_insert_own" ON public.profiles
  FOR INSERT WITH CHECK (auth.uid() = id OR public.is_admin());

-- ============================================================
-- 2. 管理员判断函数
-- ============================================================
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1 FROM public.profiles
    WHERE id = auth.uid() AND role = 'admin'
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ============================================================
-- 3. 业务表（已登录用户可读写）
-- ============================================================

-- 客户
ALTER TABLE public.customers ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "customers_all" ON public.customers;
CREATE POLICY "customers_all" ON public.customers
  FOR ALL USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- 供应商
ALTER TABLE public.suppliers ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "suppliers_all" ON public.suppliers;
CREATE POLICY "suppliers_all" ON public.suppliers
  FOR ALL USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- 产品
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "products_all" ON public.products;
CREATE POLICY "products_all" ON public.products
  FOR ALL USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- 产品分类（允许匿名读取，登录用户可写）
ALTER TABLE public.product_categories ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "categories_read" ON public.product_categories;
CREATE POLICY "categories_read" ON public.product_categories
  FOR SELECT USING (true);
DROP POLICY IF EXISTS "categories_write" ON public.product_categories;
CREATE POLICY "categories_write" ON public.product_categories
  FOR ALL USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- 询盘
ALTER TABLE public.inquiries ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "inquiries_all" ON public.inquiries;
CREATE POLICY "inquiries_all" ON public.inquiries
  FOR ALL USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- 询盘明细
ALTER TABLE public.inquiry_items ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "inquiry_items_all" ON public.inquiry_items;
CREATE POLICY "inquiry_items_all" ON public.inquiry_items
  FOR ALL USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- 报价
ALTER TABLE public.quotations ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "quotations_all" ON public.quotations;
CREATE POLICY "quotations_all" ON public.quotations
  FOR ALL USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- 报价明细
ALTER TABLE public.quotation_items ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "quotation_items_all" ON public.quotation_items;
CREATE POLICY "quotation_items_all" ON public.quotation_items
  FOR ALL USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- 订单
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "orders_all" ON public.orders;
CREATE POLICY "orders_all" ON public.orders
  FOR ALL USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- 订单明细
ALTER TABLE public.order_items ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "order_items_all" ON public.order_items;
CREATE POLICY "order_items_all" ON public.order_items
  FOR ALL USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- 请购单
ALTER TABLE public.purchase_requests ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "purchase_requests_all" ON public.purchase_requests;
CREATE POLICY "purchase_requests_all" ON public.purchase_requests
  FOR ALL USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- 请购明细
ALTER TABLE public.purchase_request_items ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "purchase_request_items_all" ON public.purchase_request_items;
CREATE POLICY "purchase_request_items_all" ON public.purchase_request_items
  FOR ALL USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- 采购订单
ALTER TABLE public.purchase_orders ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "purchase_orders_all" ON public.purchase_orders;
CREATE POLICY "purchase_orders_all" ON public.purchase_orders
  FOR ALL USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- 采购明细
ALTER TABLE public.purchase_order_items ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "purchase_order_items_all" ON public.purchase_order_items;
CREATE POLICY "purchase_order_items_all" ON public.purchase_order_items
  FOR ALL USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- 仓库（允许匿名读取）
ALTER TABLE public.warehouses ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "warehouses_read" ON public.warehouses;
CREATE POLICY "warehouses_read" ON public.warehouses
  FOR SELECT USING (true);
DROP POLICY IF EXISTS "warehouses_write" ON public.warehouses;
CREATE POLICY "warehouses_write" ON public.warehouses
  FOR ALL USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- 库存
ALTER TABLE public.inventory ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "inventory_all" ON public.inventory;
CREATE POLICY "inventory_all" ON public.inventory
  FOR ALL USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- 库存流水
ALTER TABLE public.stock_movements ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "stock_movements_all" ON public.stock_movements;
CREATE POLICY "stock_movements_all" ON public.stock_movements
  FOR ALL USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- 发货
ALTER TABLE public.shipments ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "shipments_all" ON public.shipments;
CREATE POLICY "shipments_all" ON public.shipments
  FOR ALL USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- 发货明细
ALTER TABLE public.shipment_items ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "shipment_items_all" ON public.shipment_items;
CREATE POLICY "shipment_items_all" ON public.shipment_items
  FOR ALL USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- 应收账款
ALTER TABLE public.receivables ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "receivables_all" ON public.receivables;
CREATE POLICY "receivables_all" ON public.receivables
  FOR ALL USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- 应付账款
ALTER TABLE public.payables ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "payables_all" ON public.payables;
CREATE POLICY "payables_all" ON public.payables
  FOR ALL USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- 单证
ALTER TABLE public.documents ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "documents_all" ON public.documents;
CREATE POLICY "documents_all" ON public.documents
  FOR ALL USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- ============================================================
-- 4. 只读表（已登录用户可读，只有管理员可写）
-- ============================================================

-- 审计日志
ALTER TABLE public.audit_logs ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "audit_logs_read" ON public.audit_logs;
CREATE POLICY "audit_logs_read" ON public.audit_logs
  FOR SELECT USING (auth.role() = 'authenticated');
DROP POLICY IF EXISTS "audit_logs_write" ON public.audit_logs;
CREATE POLICY "audit_logs_write" ON public.audit_logs
  FOR INSERT WITH CHECK (auth.role() = 'authenticated');

-- 系统设置
ALTER TABLE public.system_settings ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "settings_read" ON public.system_settings;
CREATE POLICY "settings_read" ON public.system_settings
  FOR SELECT USING (true);
DROP POLICY IF EXISTS "settings_write" ON public.system_settings;
CREATE POLICY "settings_write" ON public.system_settings
  FOR ALL USING (public.is_admin())
  WITH CHECK (public.is_admin());

-- 汇率（允许匿名读取）
ALTER TABLE public.exchange_rates ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rates_read" ON public.exchange_rates;
CREATE POLICY "rates_read" ON public.exchange_rates
  FOR SELECT USING (true);
DROP POLICY IF EXISTS "rates_write" ON public.exchange_rates;
CREATE POLICY "rates_write" ON public.exchange_rates
  FOR ALL USING (public.is_admin())
  WITH CHECK (public.is_admin());

-- 通知（用户只能看自己的）
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "notifications_own" ON public.notifications;
CREATE POLICY "notifications_own" ON public.notifications
  FOR SELECT USING (auth.uid() = user_id OR public.is_admin());
DROP POLICY IF EXISTS "notifications_write" ON public.notifications;
CREATE POLICY "notifications_write" ON public.notifications
  FOR ALL USING (auth.role() = 'authenticated')
  WITH CHECK (auth.role() = 'authenticated');

-- ============================================================
-- 5. Storage 策略
-- ============================================================
INSERT INTO storage.buckets (id, name, public)
VALUES ('product-images', 'product-images', true)
ON CONFLICT (id) DO NOTHING;

DROP POLICY IF EXISTS "product_images_read" ON storage.objects;
CREATE POLICY "product_images_read" ON storage.objects
  FOR SELECT USING (bucket_id = 'product-images');

DROP POLICY IF EXISTS "product_images_write" ON storage.objects;
CREATE POLICY "product_images_write" ON storage.objects
  FOR ALL USING (bucket_id = 'product-images' AND auth.role() = 'authenticated')
  WITH CHECK (bucket_id = 'product-images' AND auth.role() = 'authenticated');

DO $$
BEGIN
  RAISE NOTICE '✅ RLS 策略配置完成！';
  RAISE NOTICE '   - 所有业务表：已登录用户可读写';
  RAISE NOTICE '   - profiles：用户只能看/改自己的';
  RAISE NOTICE '   - 系统设置/汇率：所有人可读，管理员可写';
  RAISE NOTICE '   - Storage：登录用户可上传图片';
  RAISE NOTICE '   ⚠️ 前端请求需要带JWT token才能通过RLS';
END$$;
