-- =============================================================================
-- Case Study   : Laporan Eksekutif Bulanan Hotel (TravelKita)
-- Course       : Mahir Date & Time (NgulikSQL)
-- Dialect      : DuckDB
-- Business Rule: Hitung booking, total revenue, dan rata-rata lama menginap
--                per bulan check-in; abaikan booking berstatus 'dibatalkan'.
-- Techniques   : STRFTIME, DATEDIFF, Conditional Filtering, Aggregation
-- =============================================================================

SELECT
    STRFTIME(tanggal_checkin, '%Y-%m') AS bulan,
    COUNT(*) AS jml_booking,
    SUM(total_harga) AS revenue,
    ROUND(AVG(DATEDIFF('day', tanggal_checkin, tanggal_checkout)), 2) AS rata_malam
FROM pemesanan
WHERE status <> 'dibatalkan'
GROUP BY STRFTIME(tanggal_checkin, '%Y-%m')
ORDER BY bulan ASC;
