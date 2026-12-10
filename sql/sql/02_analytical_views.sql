/* ============================================================================
   Proje: Instacart Market Basket & Customer Retention Analysis
   Dosya: 02_analytical_views.sql
   Açıklama: BI dashboard katmanını besleyen 6 modüler SQL VIEW yapısı
   ============================================================================ */

USE instacart_db;
GO

-- 1. Yönetici KPI Özeti
CREATE OR ALTER VIEW dbo.vw_kpi_summary AS
SELECT 
    COUNT(DISTINCT order_id) AS toplam_siparis,
    COUNT(*) AS toplam_urun_satisi,
    CAST(COUNT(*) * 1.0 / COUNT(DISTINCT order_id) AS DECIMAL(10, 2)) AS ort_sepet_buyuklugu,
    CAST(SUM(CAST(reordered AS BIGINT)) * 100.0 / COUNT(*) AS DECIMAL(5, 2)) AS yeniden_siparis_orani_pct
FROM order_products__prior;
GO

-- 2. Departman ve Reyon Performans Özeti
CREATE OR ALTER VIEW dbo.vw_department_aisle_summary AS
SELECT 
    d.department,
    a.aisle,
    COUNT(*) AS toplam_urun_satisi,
    CAST(SUM(CAST(op.reordered AS BIGINT)) * 100.0 / COUNT(*) AS DECIMAL(5, 2)) AS yeniden_siparis_orani_pct
FROM order_products__prior op
INNER JOIN products p ON op.product_id = p.product_id
INNER JOIN departments d ON p.department_id = d.department_id
INNER JOIN aisles a ON p.aisle_id = a.aisle_id
GROUP BY d.department, a.aisle;
GO

-- 3. Gün ve Saat Bazlı Sipariş Zamanlaması (Isı Haritası Verisi)
CREATE OR ALTER VIEW dbo.vw_order_timing AS
SELECT 
    order_dow AS haftanin_gunu,
    order_hour_of_day AS gunun_saati,
    COUNT(order_id) AS siparis_sayisi
FROM orders
WHERE eval_set = 'prior'
GROUP BY order_dow, order_hour_of_day;
GO

-- 4. Yeniden Sipariş Döngüsü (Gün Aralığı Dağılımı)
CREATE OR ALTER VIEW dbo.vw_reorder_cycle AS
SELECT 
    CAST(days_since_prior_order AS INT) AS gecen_gun_sayisi,
    COUNT(order_id) AS siparis_sayisi
FROM orders
WHERE eval_set = 'prior' 
  AND days_since_prior_order IS NOT NULL
GROUP BY CAST(days_since_prior_order AS INT);
GO

-- 5. Sepet Birlikteliği: En Sık Birlikte Alınan İlk 50 Ürün Çifti
CREATE OR ALTER VIEW dbo.vw_market_basket_pairs AS
WITH top_products AS (
    SELECT TOP 200 product_id
    FROM order_products__prior
    GROUP BY product_id
    ORDER BY COUNT(*) DESC
)
SELECT TOP 50
    p1.product_name AS urun_1,
    p2.product_name AS urun_2,
    COUNT(*) AS birlikte_alinma_sayisi
FROM order_products__prior op1
INNER JOIN top_products tp1 ON op1.product_id = tp1.product_id
INNER JOIN order_products__prior op2 
    ON op1.order_id = op2.order_id 
    AND op1.product_id < op2.product_id
INNER JOIN top_products tp2 ON op2.product_id = tp2.product_id
INNER JOIN products p1 ON op1.product_id = p1.product_id
INNER JOIN products p2 ON op2.product_id = p2.product_id
GROUP BY p1.product_name, p2.product_name
ORDER BY birlikte_alinma_sayisi DESC;
GO

-- 6. Müşteri Sadakat Segmentleri
CREATE OR ALTER VIEW dbo.vw_customer_segments AS
WITH user_metrics AS (
    SELECT 
        o.user_id,
        COUNT(DISTINCT o.order_id) AS toplam_siparis,
        AVG(CAST(op.reordered AS FLOAT)) * 100.0 AS ort_yeniden_siparis_pct
    FROM orders o
    INNER JOIN order_products__prior op ON o.order_id = op.order_id
    WHERE o.eval_set = 'prior'
    GROUP BY o.user_id
)
SELECT 
    CASE 
        WHEN toplam_siparis BETWEEN 1 AND 4 THEN 'Yeni / Seyrek (1-4)'
        WHEN toplam_siparis BETWEEN 5 AND 14 THEN 'Düzenli (5-14)'
        WHEN toplam_siparis BETWEEN 15 AND 29 THEN 'Sadık (15-29)'
        ELSE 'VIP (30+)'
    END AS musteri_segmenti,
    COUNT(user_id) AS musteri_sayisi,
    CAST(AVG(CAST(toplam_siparis AS FLOAT)) AS DECIMAL(10, 2)) AS ort_siparis_sayisi,
    CAST(AVG(ort_yeniden_siparis_pct) AS DECIMAL(5, 2)) AS ort_yeniden_siparis_pct
FROM user_metrics
GROUP BY 
    CASE 
        WHEN toplam_siparis BETWEEN 1 AND 4 THEN 'Yeni / Seyrek (1-4)'
        WHEN toplam_siparis BETWEEN 5 AND 14 THEN 'Düzenli (5-14)'
        WHEN toplam_siparis BETWEEN 15 AND 29 THEN 'Sadık (15-29)'
        ELSE 'VIP (30+)'
    END;
GO
