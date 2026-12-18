-- =============================================================================
-- Case Study   : Capaian Target Omzet Minggu 1 per Cabang (KopiNusa)
-- Course       : Mahir Query Best Practice (NgulikSQL)
-- Dialect      : DuckDB
-- Business Rule: Bandingkan omzet kotor (qty * harga_satuan) dari pesanan valid
--                minggu 1 terhadap target_minggu_1; tampilkan hanya cabang yang
--                memiliki target, urut dari persentase capaian tertinggi.
-- Techniques   : Reusable CTE Grain, Anti-Fan-Out Aggregation, NULLIF Safe Div
-- =============================================================================

WITH pesanan_valid AS (
    SELECT
        ps.id AS pesanan_id,
        ps.cabang_id
    FROM pesanan ps
    LEFT JOIN voucher v ON v.id = ps.voucher_id
    WHERE ps.status = 'selesai'
      AND ps.tanggal BETWEEN DATE '2025-01-01' AND DATE '2025-01-07'
      AND COALESCE(v.diskon_persen, 0) <= 20
),
omzet_cabang AS (
    SELECT
        pv.cabang_id,
        SUM(dp.qty * dp.harga_satuan) AS omzet
    FROM pesanan_valid pv
    JOIN detail_pesanan dp ON dp.pesanan_id = pv.pesanan_id
    GROUP BY pv.cabang_id
)
SELECT
    c.nama_cabang,
    tc.target_minggu_1 AS target,
    COALESCE(oc.omzet, 0) AS omzet,
    ROUND(
        100.0 * COALESCE(oc.omzet, 0) / NULLIF(tc.target_minggu_1, 0),
        1
    ) AS persen_capai
FROM target_cabang tc
JOIN cabang c ON c.id = tc.cabang_id
LEFT JOIN omzet_cabang oc ON oc.cabang_id = tc.cabang_id
WHERE tc.target_minggu_1 IS NOT NULL
ORDER BY persen_capai DESC, c.nama_cabang ASC;
