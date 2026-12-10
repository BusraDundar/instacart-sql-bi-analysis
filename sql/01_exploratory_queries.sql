/* ============================================================================
   Proje: Instacart Market Basket & Customer Retention Analysis
   Dosya: 01_exploratory_queries.sql
   Açıklama: 32.4M+ sipariş kaydı üzerinde iş soruları ve davranışsal T-SQL analizleri
   ============================================================================ */

USE instacart_db;
GO

-- 1. Genel Hacim ve Temel Sepet KPI Özeti
SELECT 
    COUNT(DISTINCT op.order_id) AS toplam_siparis,
    COUNT(*) AS toplam_urun_satisi,
    CAST(COUNT(*) * 1.0 / COUNT(DISTINCT op.order_id) AS DECIMAL(10, 2)) AS ort_sepet_buyuklugu,
    CAST(SUM(CAST(op.reordered AS BIGINT)) * 100.0 / COUNT(*) AS DECIMAL(5, 2)) AS yeniden_siparis_orani_pct
FROM order_products__prior op;

-- 2. Departman Bazlı Satış Hacmi, Pay (%) ve Kümülatif Pareto Dağılımı
WITH dept_sales AS (
    SELECT 
        d.department,
        COUNT(*) AS toplam_urun_satisi
    FROM order_products__prior op
    INNER JOIN products p ON op.product_id = p.product_id
    INNER JOIN departments d ON p.department_id = d.department_id
    GROUP BY d.department
)
SELECT 
    department,
    toplam_urun_satisi,
    CAST(toplam_urun_satisi * 100.0 / SUM(toplam_urun_satisi) OVER () AS DECIMAL(5, 2)) AS hacim_payi_pct,
    CAST(
        SUM(toplam_urun_satisi) OVER (ORDER BY toplam_urun_satisi DESC ROWS UNBOUNDED PRECEDING) * 100.0 
        / SUM(toplam_urun_satisi) OVER () 
    AS DECIMAL(5, 2)) AS kumulatif_pay_pct
FROM dept_sales
ORDER BY toplam_urun_satisi DESC;

-- 3. Her Departmanın En Çok Satan İlk 3 Reyonu (Window Function: DENSE_RANK)
WITH aisle_rank AS (
    SELECT 
        d.department,
        a.aisle,
        COUNT(*) AS urun_satisi,
        DENSE_RANK() OVER (PARTITION BY d.department ORDER BY COUNT(*) DESC) AS reyon_sirasi
    FROM order_products__prior op
    INNER JOIN products p ON op.product_id = p.product_id
    INNER JOIN departments d ON p.department_id = d.department_id
    INNER JOIN aisles a ON p.aisle_id = a.aisle_id
    GROUP BY d.department, a.aisle
)
SELECT department, reyon_sirasi, aisle, urun_satisi
FROM aisle_rank
WHERE reyon_sirasi <= 3
ORDER BY department, reyon_sirasi;

-- 4. Haftanın Günü ve Günün Saatine Göre Sipariş Yoğunluğu
SELECT 
    order_dow AS haftanin_gunu,
    order_hour_of_day AS gunun_saati,
    COUNT(order_id) AS siparis_sayisi
FROM orders
WHERE eval_set = 'prior'
GROUP BY order_dow, order_hour_of_day
ORDER BY haftanin_gunu, gunun_saati;

-- 5. Yeniden Sipariş Döngüsü ve Günlük Değişim Trendi (Window Function: LAG)
WITH cycle_counts AS (
    SELECT 
        CAST(days_since_prior_order AS INT) AS gecen_gun_sayisi,
        COUNT(order_id) AS siparis_sayisi
    FROM orders
    WHERE eval_set = 'prior' 
      AND days_since_prior_order IS NOT NULL
    GROUP BY CAST(days_since_prior_order AS INT)
)
SELECT 
    gecen_gun_sayisi,
    siparis_sayisi,
    LAG(siparis_sayisi) OVER (ORDER BY gecen_gun_sayisi) AS onceki_gun_siparis,
    siparis_sayisi - LAG(siparis_sayisi) OVER (ORDER BY gecen_gun_sayisi) AS gunluk_fark
FROM cycle_counts
ORDER BY gecen_gun_sayisi;

-- 6. Sepet Birlikteliği Analizi: En Sık Birlikte Alınan İlk 20 Ürün Çifti
WITH top_products AS (
    SELECT TOP 200 product_id
    FROM order_products__prior
    GROUP BY product_id
    ORDER BY COUNT(*) DESC
)
SELECT TOP 20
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

-- 7. Sepete Eklenme Sırasına Göre Yeniden Sipariş Eğilimi
SELECT 
    add_to_cart_order AS sepet_sirasi,
    COUNT(*) AS toplam_eklenme,
    CAST(SUM(CAST(reordered AS BIGINT)) * 100.0 / COUNT(*) AS DECIMAL(5, 2)) AS yeniden_siparis_pct
FROM order_products__prior
WHERE add_to_cart_order <= 15
GROUP BY add_to_cart_order
ORDER BY add_to_cart_order;

-- 8. Müşteri Sipariş Sıklığı Segmentasyonu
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
        WHEN toplam_siparis BETWEEN 1 AND 4 THEN '1 - Yeni / Seyrek (1-4 Sipariş)'
        WHEN toplam_siparis BETWEEN 5 AND 14 THEN '2 - Düzenli (5-14 Sipariş)'
        WHEN toplam_siparis BETWEEN 15 AND 29 THEN '3 - Sadık (15-29 Sipariş)'
        ELSE '4 - VIP / Süper Sadık (30+ Sipariş)'
    END AS musteri_segmenti,
    COUNT(user_id) AS musteri_sayisi,
    CAST(AVG(CAST(toplam_siparis AS FLOAT)) AS DECIMAL(10, 2)) AS ort_siparis_sayisi,
    CAST(AVG(ort_yeniden_siparis_pct) AS DECIMAL(5, 2)) AS ort_yeniden_siparis_pct
FROM user_metrics
GROUP BY 
    CASE 
        WHEN toplam_siparis BETWEEN 1 AND 4 THEN '1 - Yeni / Seyrek (1-4 Sipariş)'
        WHEN toplam_siparis BETWEEN 5 AND 14 THEN '2 - Düzenli (5-14 Sipariş)'
        WHEN toplam_siparis BETWEEN 15 AND 29 THEN '3 - Sadık (15-29 Sipariş)'
        ELSE '4 - VIP / Süper Sadık (30+ Sipariş)'
    END
ORDER BY musteri_segmenti;

-- 9. Günün Saatlerine Göre Ortalama Sepet Büyüklüğü
WITH order_sizes AS (
    SELECT 
        o.order_id,
        o.order_hour_of_day,
        COUNT(op.product_id) AS urun_adedi
    FROM orders o
    INNER JOIN order_products__prior op ON o.order_id = op.order_id
    WHERE o.eval_set = 'prior'
    GROUP BY o.order_id, o.order_hour_of_day
)
SELECT 
    order_hour_of_day AS gunun_saati,
    COUNT(order_id) AS siparis_sayisi,
    CAST(AVG(CAST(urun_adedi AS FLOAT)) AS DECIMAL(10, 2)) AS ort_sepet_buyuklugu
FROM order_sizes
GROUP BY order_hour_of_day
ORDER BY gunun_saati;

-- 10. En Yüksek Sadakat (Reorder) Oranına Sahip İlk 15 Ürün (Min. 1.000 Sipariş)
SELECT TOP 15
    p.product_name,
    d.department,
    COUNT(*) AS toplam_siparis,
    CAST(SUM(CAST(op.reordered AS BIGINT)) * 100.0 / COUNT(*) AS DECIMAL(5, 2)) AS yeniden_siparis_pct
FROM order_products__prior op
INNER JOIN products p ON op.product_id = p.product_id
INNER JOIN departments d ON p.department_id = d.department_id
GROUP BY p.product_name, d.department
HAVING COUNT(*) >= 1000
ORDER BY yeniden_siparis_pct DESC;
