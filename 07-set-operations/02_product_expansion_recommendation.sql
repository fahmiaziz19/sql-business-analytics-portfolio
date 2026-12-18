-- =============================================================================
-- Case Study   : Rekomendasi Ekspansi Katalog Produk Surabaya (RagamMart)
-- Course       : Mahir Set Operations (NgulikSQL)
-- Dialect      : DuckDB
-- Business Rule: Identifikasi produk yang sudah laku di Jakarta sekaligus
--                Bandung namun belum pernah terjual di Surabaya, lalu ukur
--                potensi omzet gabungannya sebagai dasar prioritas bisnis.
-- Techniques   : Multi-CTE, INTERSECT, EXCEPT, UNION ALL, Aggregation
-- =============================================================================

WITH kandidat_produk AS (
    -- Precedence SQL standar: INTERSECT dieksekusi lebih dulu daripada EXCEPT
    SELECT produk_id FROM penjualan_jakarta
    INTERSECT
    SELECT produk_id FROM penjualan_bandung
    EXCEPT
    SELECT produk_id FROM penjualan_surabaya
),
transaksi_jkt_bdg AS (
    SELECT produk_id, total FROM penjualan_jakarta
    UNION ALL
    SELECT produk_id, total FROM penjualan_bandung
)
SELECT
    p.nama,
    p.kategori,
    SUM(t.total) AS omzet_jkt_bdg
FROM kandidat_produk k
JOIN transaksi_jkt_bdg t ON t.produk_id = k.produk_id
JOIN produk p ON p.id = k.produk_id
GROUP BY p.id, p.nama, p.kategori
ORDER BY omzet_jkt_bdg DESC;
-- Catatan: tambahkan LIMIT 3 jika langsung dibatasi ke 3 kandidat teratas.
