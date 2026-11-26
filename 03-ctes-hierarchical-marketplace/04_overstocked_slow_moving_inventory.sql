/*
 * Business Case : High-Stock / Slow-Moving Active Inventory Identification
 * Stakeholder   : Inventory & Pricing Operations Team
 * Domain Schema : NusaBeli E-Commerce (produk, detail_pesanan, pesanan)
 * SQL Concepts  : Modular CTEs, LEFT JOIN, CROSS JOIN Global Benchmark
 * Key Logic     : Computes completed unit velocity across all active SKUs (retaining
 *                 zero-sale items via LEFT JOIN) and flags SKUs with zero sales or
 *                 below-average unit velocity for promotional intervention.
 */

WITH ringkasan_produk AS (
    SELECT 
        p.nama_produk,
        p.stok,
        SUM(CASE WHEN ps.status = 'selesai' THEN dp.jumlah ELSE 0 END) AS total_terjual
    FROM produk p
    LEFT JOIN detail_pesanan dp ON p.id = dp.produk_id
    LEFT JOIN pesanan ps ON dp.pesanan_id = ps.id
    WHERE p.is_aktif = TRUE
    GROUP BY p.id, p.nama_produk, p.stok
),
rata_rata AS (
    SELECT AVG(total_terjual) AS avg_terjual
    FROM ringkasan_produk
)
SELECT 
    rp.nama_produk,
    rp.stok,
    rp.total_terjual,
    CASE 
        WHEN rp.total_terjual = 0 THEN 'Belum Terjual'
        ELSE 'Di Bawah Rata-Rata'
    END AS status_penjualan
FROM ringkasan_produk rp
CROSS JOIN rata_rata rr
WHERE rp.total_terjual = 0 
   OR rp.total_terjual < rr.avg_terjual
ORDER BY rp.stok DESC;
