/*
 * Business Case : Gross Merchandise Value (GMV) Rollup by Root Category
 * Stakeholder   : Chief Financial Officer (CFO)
 * Domain Schema : NusaBeli E-Commerce (kategori, produk, detail_pesanan, pesanan)
 * SQL Concepts  : WITH RECURSIVE Tree Traversal, Fact-Table Line-Item Aggregation
 * Key Logic     : Propagates root category identifiers down through arbitrary
 *                 subcategory levels so completed line-item revenue (jumlah * harga_satuan)
 *                 rolls up accurately to top-level categories.
 */

WITH RECURSIVE root_category AS (
    SELECT
        id AS kategori_id,
        id AS root_id,
        nama_kategori AS kategori_utama
    FROM kategori
    WHERE parent_id IS NULL

    UNION ALL

    SELECT
        k.id,
        rc.root_id,
        rc.kategori_utama
    FROM kategori k
    JOIN root_category rc ON k.parent_id = rc.kategori_id
)
SELECT 
    rc.kategori_utama,
    SUM(dp.harga_satuan * dp.jumlah) AS total_revenue
FROM root_category rc
JOIN produk pr ON pr.kategori_id = rc.kategori_id
JOIN detail_pesanan dp ON dp.produk_id = pr.id
JOIN pesanan ps ON dp.pesanan_id = ps.id
WHERE ps.status = 'selesai'
GROUP BY rc.root_id, rc.kategori_utama
ORDER BY total_revenue DESC;
