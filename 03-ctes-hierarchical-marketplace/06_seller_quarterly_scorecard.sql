/*
 * Business Case : Multi-Dimensional Seller Quarterly Performance Scorecard
 * Stakeholder   : VP of Marketplace
 * Domain Schema : NusaBeli E-Commerce (penjual, produk, detail_pesanan, pesanan, review)
 * SQL Concepts  : 3-CTE Grain Isolation (Anti-Fan-Out), COUNT(DISTINCT ...), LEFT JOIN
 * Key Logic     : Isolates active catalog count, completed order GMV/unique buyers,
 *                 and product review ratings in separate CTEs before joining to penjual
 *                 so sellers with zero sales remain intact and metrics never inflate.
 */

WITH produk_penjual AS (
    SELECT 
        penjual_id,
        COUNT(id) AS jumlah_produk
    FROM produk
    WHERE is_aktif = TRUE
    GROUP BY penjual_id
),
penjualan_penjual AS (
    SELECT 
        p.penjual_id,
        SUM(dp.jumlah * dp.harga_satuan) AS total_revenue,
        COUNT(DISTINCT ps.pelanggan_id) AS jumlah_pelanggan_unik
    FROM produk p
    JOIN detail_pesanan dp ON p.id = dp.produk_id
    JOIN pesanan ps ON dp.pesanan_id = ps.id
    WHERE ps.status = 'selesai'
    GROUP BY p.penjual_id
),
review_penjual AS (
    SELECT 
        p.penjual_id,
        ROUND(AVG(r.rating), 1) AS avg_rating_review
    FROM produk p
    JOIN review r ON p.id = r.produk_id
    GROUP BY p.penjual_id
)
SELECT 
    pj.nama AS nama_penjual,
    COALESCE(pr.jumlah_produk, 0) AS jumlah_produk,
    COALESCE(pp.total_revenue, 0) AS total_revenue,
    rp.avg_rating_review,
    COALESCE(pp.jumlah_pelanggan_unik, 0) AS jumlah_pelanggan_unik
FROM penjual pj
LEFT JOIN produk_penjual pr ON pj.id = pr.penjual_id
LEFT JOIN penjualan_penjual pp ON pj.id = pp.penjual_id
LEFT JOIN review_penjual rp ON pj.id = rp.penjual_id
ORDER BY total_revenue DESC;
