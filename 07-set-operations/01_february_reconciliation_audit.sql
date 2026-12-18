-- =============================================================================
-- Case Study   : Audit Rekonsiliasi Dua Arah Transaksi Februari 2024 (RagamMart)
-- Course       : Mahir Set Operations (NgulikSQL)
-- Dialect      : DuckDB
-- Business Rule: Bandingkan seluruh kode transaksi Februari 2024 dari cabang
--                Jakarta, Bandung, dan Surabaya terhadap rekap_pusat untuk
--                mendeteksi transaksi belum dilaporkan maupun data hantu.
-- Techniques   : CTE, UNION ALL, Two-Way EXCEPT
-- Note         : Rentang half-open (< 2024-03-01) aman untuk tahun kabisat 2024.
-- =============================================================================

WITH cabang_feb AS (
    SELECT kode_transaksi
    FROM penjualan_jakarta
    WHERE tanggal >= DATE '2024-02-01'
      AND tanggal <  DATE '2024-03-01'
    UNION ALL
    SELECT kode_transaksi
    FROM penjualan_bandung
    WHERE tanggal >= DATE '2024-02-01'
      AND tanggal <  DATE '2024-03-01'
    UNION ALL
    SELECT kode_transaksi
    FROM penjualan_surabaya
    WHERE tanggal >= DATE '2024-02-01'
      AND tanggal <  DATE '2024-03-01'
)
SELECT
    'belum masuk pusat' AS status,
    kode_transaksi
FROM (
    SELECT kode_transaksi FROM cabang_feb
    EXCEPT
    SELECT kode_transaksi FROM rekap_pusat
) AS belum_lapor
UNION ALL
SELECT
    'tidak ada di cabang' AS status,
    kode_transaksi
FROM (
    SELECT kode_transaksi FROM rekap_pusat
    EXCEPT
    SELECT kode_transaksi FROM cabang_feb
) AS data_hantu
ORDER BY status ASC, kode_transaksi ASC;
