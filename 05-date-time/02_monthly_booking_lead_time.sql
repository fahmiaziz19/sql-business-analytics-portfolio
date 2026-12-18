-- =============================================================================
-- Case Study   : Analisis Booking Lead Time per Bulan (TravelKita)
-- Course       : Mahir Date & Time (NgulikSQL)
-- Dialect      : DuckDB
-- Business Rule: Ukur jeda hari antara tanggal pemesanan (TIMESTAMP -> DATE)
--                dan tanggal check-in per bulan pemesanan (exclude 'dibatalkan').
-- Techniques   : DATE_TRUNC, CAST TIMESTAMP to DATE, DATEDIFF
-- =============================================================================

SELECT
    CAST(DATE_TRUNC('month', tanggal_pesan) AS DATE) AS bulan_pesan,
    COUNT(*) AS jml,
    ROUND(
        AVG(DATEDIFF('day', CAST(tanggal_pesan AS DATE), tanggal_checkin)),
        1
    ) AS rata_lead_hari
FROM pemesanan
WHERE status <> 'dibatalkan'
GROUP BY CAST(DATE_TRUNC('month', tanggal_pesan) AS DATE)
ORDER BY bulan_pesan ASC;
