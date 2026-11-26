/*
 * Business Case : Single-Row Executive Marketplace Health Snapshot
 * Stakeholder   : Chief Executive Officer (CEO)
 * Domain Schema : NusaBeli E-Commerce (penjual, pelanggan, produk, pesanan, review)
 * SQL Concepts  : 4 Single-Row Domain CTEs, CROSS JOIN Consolidation, Anti-Joins
 * Key Logic     : Computes supply-side, demand-side, catalog, and transaction KPIs
 *                 independently at each table's native grain and merges them via
 *                 CROSS JOIN into a single executive summary row.
 */

WITH metrik_penjual AS (
    SELECT COUNT(id) AS total_penjual
    FROM penjual
),
metrik_pelanggan AS (
    SELECT 
        COUNT(pl.id) AS total_pelanggan,
        COUNT(CASE WHEN ps.pelanggan_id IS NULL THEN 1 END) AS pelanggan_tanpa_pesanan
    FROM pelanggan pl
    LEFT JOIN (
        SELECT DISTINCT pelanggan_id 
        FROM pesanan
    ) ps ON pl.id = ps.pelanggan_id
),
metrik_produk AS (
    SELECT 
        COUNT(CASE WHEN pr.is_aktif = TRUE THEN 1 END) AS total_produk_aktif,
        COUNT(CASE WHEN rv.produk_id IS NULL THEN 1 END) AS produk_tanpa_review
    FROM produk pr
    LEFT JOIN (
        SELECT DISTINCT produk_id 
        FROM review
    ) rv ON pr.id = rv.produk_id
),
metrik_pesanan AS (
    SELECT 
        COUNT(id) AS total_pesanan_selesai,
        COALESCE(SUM(total), 0) AS total_revenue,
        ROUND(AVG(total)) AS avg_order_value
    FROM pesanan
    WHERE status = 'selesai'
)
SELECT 
    mpj.total_penjual,
    mpl.total_pelanggan,
    mpr.total_produk_aktif,
    mps.total_pesanan_selesai,
    mps.total_revenue,
    mps.avg_order_value,
    mpl.pelanggan_tanpa_pesanan,
    mpr.produk_tanpa_review
FROM metrik_penjual mpj
CROSS JOIN metrik_pelanggan mpl
CROSS JOIN metrik_produk mpr
CROSS JOIN metrik_pesanan mps;
