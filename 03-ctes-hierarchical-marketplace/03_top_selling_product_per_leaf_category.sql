/*
 * Business Case : Best-Selling SKU per Leaf Category with Price Tie-Breaker
 * Stakeholder   : Product Manager
 * Domain Schema : NusaBeli E-Commerce (kategori, produk, detail_pesanan, pesanan)
 * SQL Concepts  : NOT EXISTS Leaf Detection, Modular CTE, Correlated Subquery
 * Key Logic     : Isolates terminal leaf categories (categories with no child nodes),
 *                 aggregates completed unit sales per SKU, and selects the single
 *                 top performer per category using higher unit price to break ties.
 */

WITH leaf_category AS (
    SELECT 
        k.id,
        k.nama_kategori
    FROM kategori k
    WHERE NOT EXISTS (
        SELECT 1 
        FROM kategori sub 
        WHERE sub.parent_id = k.id
    )
),
penjualan_produk AS (
    SELECT 
        lc.id AS kategori_id,
        lc.nama_kategori,
        pr.id AS produk_id,
        pr.nama_produk,
        pr.harga,
        SUM(dp.jumlah) AS total_terjual
    FROM leaf_category lc
    JOIN produk pr ON pr.kategori_id = lc.id
    JOIN detail_pesanan dp ON dp.produk_id = pr.id
    JOIN pesanan ps ON dp.pesanan_id = ps.id
    WHERE ps.status = 'selesai'
    GROUP BY lc.id, lc.nama_kategori, pr.id, pr.nama_produk, pr.harga
)
SELECT 
    pp1.nama_kategori,
    pp1.nama_produk,
    pp1.total_terjual
FROM penjualan_produk pp1
WHERE pp1.produk_id = (
    SELECT pp2.produk_id
    FROM penjualan_produk pp2
    WHERE pp2.kategori_id = pp1.kategori_id
    ORDER BY pp2.total_terjual DESC, pp2.harga DESC
    LIMIT 1
)
ORDER BY pp1.total_terjual DESC, pp1.nama_kategori ASC;
