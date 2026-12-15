-- ============================================================
-- 测试数据（含图片）- 用于验证全流程
-- ============================================================

-- 先确保Storage bucket存在
INSERT INTO storage.buckets (id, name, public)
VALUES ('product-images', 'product-images', true)
ON CONFLICT (id) DO NOTHING;

-- Storage策略（允许所有操作）
DROP POLICY IF EXISTS "Product images all access" ON storage.objects;
CREATE POLICY "Product images all access" ON storage.objects
  FOR ALL USING (bucket_id = 'product-images')
  WITH CHECK (bucket_id = 'product-images');

-- 测试产品（使用Unsplash的图片URL作为图片源）
INSERT INTO public.products (code, name, name_en, oem_number, category_id, category_name, brand, cost_price, sale_price, unit, weight_kg, package_length_cm, package_width_cm, package_height_cm, status, applicable_models, description, image_urls) VALUES
  ('PD-TEST-001', '高性能刹车片-测试', 'Performance Brake Pad', 'OEM-TEST-001',
    (SELECT id FROM public.product_categories WHERE code='CAT001-1'), '刹车片', 'Bosch',
    45.00, 78.00, '套', 1.5, 30, 20, 6, 'active',
    ARRAY['Toyota Camry', 'Honda Accord'],
    '高性能刹车片，适用于日系车型，耐磨耐高温',
    ARRAY['https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=400']
  ),
  ('PD-TEST-002', '机油滤芯-测试', 'Oil Filter', 'OEM-TEST-002',
    (SELECT id FROM public.product_categories WHERE code='CAT002'), '发动机配件', 'Mann',
    15.00, 28.00, '个', 0.35, 12, 8, 3, 'active',
    ARRAY['VW Passat', 'Audi A4'],
    '原厂品质机油滤芯',
    ARRAY['https://images.unsplash.com/photo-1486262715619-67b85e0b08d3?w=400']
  ),
  ('PD-TEST-003', '轴承6203-测试', 'Ball Bearing 6203', 'OEM-TEST-003',
    (SELECT id FROM public.product_categories WHERE code='CAT004'), '轴承', 'SKF',
    10.00, 20.00, '个', 0.15, 8, 8, 2, 'active',
    ARRAY['Universal'],
    '深沟球轴承，通用型',
    ARRAY['https://images.unsplash.com/photo-1581094794329-c8112a89af12?w=400']
  )
ON CONFLICT (code) DO NOTHING;

-- 测试客户
INSERT INTO public.customers (code, name, name_en, contact_person, contact_email, contact_phone, country, address, website, level, status, credit_limit, payment_terms, preferred_currency, notes) VALUES
  ('CU-TEST-001', '测试客户-深圳', 'Test Customer Shenzhen', '测试员张三', 'test1@test.com', '13800000001', '中国', '深圳市南山区', 'www.test1.com', 'vip', 'active', 100000, 'T/T 30天', 'CNY', '测试数据'),
  ('CU-TEST-002', 'Test Customer USA', 'Test Customer USA', 'John Doe', 'john@test.com', '+1-555-0001', '美国', 'New York', 'www.test2.com', 'normal', 'active', 50000, 'T/T 60天', 'USD', 'Test data')
ON CONFLICT (code) DO NOTHING;

-- 测试询盘（引用测试客户和测试产品）
INSERT INTO public.inquiries (code, customer_id, subject, source, priority, status, notes) VALUES
  ('IN-TEST-001', (SELECT id FROM public.customers WHERE code='CU-TEST-001'), '刹车片询价-测试', 'email', 'high', 'processing', '测试询盘，需要500套刹车片'),
  ('IN-TEST-002', (SELECT id FROM public.customers WHERE code='CU-TEST-002'), 'Oil Filter Inquiry', 'website', 'medium', 'pending', 'Test inquiry for oil filters')
ON CONFLICT (code) DO NOTHING;

-- 测试询盘明细
INSERT INTO public.inquiry_items (inquiry_id, product_id, quantity, unit, target_price) VALUES
  ((SELECT id FROM public.inquiries WHERE code='IN-TEST-001'), (SELECT id FROM public.products WHERE code='PD-TEST-001'), 500, '套', 70),
  ((SELECT id FROM public.inquiries WHERE code='IN-TEST-002'), (SELECT id FROM public.products WHERE code='PD-TEST-002'), 200, '个', 25);

-- 测试报价
INSERT INTO public.quotations (code, customer_id, inquiry_id, pricing_status, status, total_amount, currency, valid_until, trade_terms, payment_terms) VALUES
  ('QT-TEST-001', (SELECT id FROM public.customers WHERE code='CU-TEST-001'), (SELECT id FROM public.inquiries WHERE code='IN-TEST-001'), 'priced', 'draft', 39000, 'CNY', CURRENT_DATE + 30, 'FOB', 'T/T 30天')
ON CONFLICT (code) DO NOTHING;

-- 测试报价明细
INSERT INTO public.quotation_items (quotation_id, product_id, quantity, unit, unit_price) VALUES
  ((SELECT id FROM public.quotations WHERE code='QT-TEST-001'), (SELECT id FROM public.products WHERE code='PD-TEST-001'), 500, '套', 78);

-- 测试订单
INSERT INTO public.orders (code, customer_id, quotation_id, order_date, delivery_date, currency, total_amount, status, trade_terms, payment_terms) VALUES
  ('OD-TEST-001', (SELECT id FROM public.customers WHERE code='CU-TEST-001'), (SELECT id FROM public.quotations WHERE code='QT-TEST-001'), CURRENT_DATE, CURRENT_DATE + 45, 'CNY', 39000, 'pending', 'FOB', 'T/T 30天')
ON CONFLICT (code) DO NOTHING;

-- 测试订单明细
INSERT INTO public.order_items (order_id, product_id, quantity, unit, unit_price) VALUES
  ((SELECT id FROM public.orders WHERE code='OD-TEST-001'), (SELECT id FROM public.products WHERE code='PD-TEST-001'), 500, '套', 78);

-- 测试供应商
INSERT INTO public.suppliers (code, name, name_en, contact_person, contact_email, contact_phone, country, address, level, status, main_category, lead_time_days, quality_rating, payment_terms, notes) VALUES
  ('SU-TEST-001', '测试供应商-东莞', 'Test Supplier', '李厂长', 'supplier@test.com', '13900000001', '中国', '东莞市长安镇', 'preferred', 'active', ARRAY['制动系统', '发动机配件'], 12, 5, 'T/T 30天', '测试供应商')
ON CONFLICT (code) DO NOTHING;

-- 测试采购订单
INSERT INTO public.purchase_orders (code, supplier_id, order_date, currency, total_amount, status, trade_terms, payment_terms) VALUES
  ('PO-TEST-001', (SELECT id FROM public.suppliers WHERE code='SU-TEST-001'), CURRENT_DATE, 'CNY', 22500, 'pending', 'EXW', 'T/T 30天')
ON CONFLICT (code) DO NOTHING;

-- 测试采购明细
INSERT INTO public.purchase_order_items (purchase_order_id, product_id, quantity, unit, unit_price) VALUES
  ((SELECT id FROM public.purchase_orders WHERE code='PO-TEST-001'), (SELECT id FROM public.products WHERE code='PD-TEST-001'), 500, '套', 45);

-- 测试发货
INSERT INTO public.shipments (code, order_id, shipment_date, shipping_method, tracking_number, total_weight, total_cartons, status) VALUES
  ('SH-TEST-001', (SELECT id FROM public.orders WHERE code='OD-TEST-001'), CURRENT_DATE + 7, 'express', 'TEST123456', 100, 25, 'draft')
ON CONFLICT (code) DO NOTHING;

-- 更新测试产品的库存
INSERT INTO public.inventory (product_id, warehouse_id, quantity, frozen_quantity)
SELECT p.id, w.id, 200, 0
FROM public.products p, public.warehouses w
WHERE p.code LIKE 'PD-TEST-%' AND w.code = 'WH001'
ON CONFLICT (product_id, warehouse_id) DO NOTHING;

DO $$
BEGIN
  RAISE NOTICE '✅ 测试数据插入完成！';
  RAISE NOTICE '   - 3个测试产品（含图片URL）';
  RAISE NOTICE '   - 2个测试客户';
  RAISE NOTICE '   - 2个测试询盘（含明细）';
  RAISE NOTICE '   - 1个测试报价（含明细）';
  RAISE NOTICE '   - 1个测试订单（含明细）';
  RAISE NOTICE '   - 1个测试供应商';
  RAISE NOTICE '   - 1个测试采购订单';
  RAISE NOTICE '   - 1个测试发货';
  RAISE NOTICE '   - 3条测试库存';
END$$;
