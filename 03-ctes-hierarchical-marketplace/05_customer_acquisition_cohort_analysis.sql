/*
 * Business Case : Customer Registration Cohort Conversion & Revenue Analysis
 * Stakeholder   : Head of Growth
 * Domain Schema : NusaBeli E-Commerce (pelanggan, pesanan)
 * SQL Concepts  : Date Truncation via STRFTIME, Cohort Aggregation, Conditional SUM
 * Key Logic     : Groups customers by registration month ('YYYY-MM') and measures
 *                 overall order conversion (any status) alongside realized GMV
 *                 from completed orders without row duplication.
 */

WITH cohort_pelanggan AS (
    SELECT 
        id AS pelanggan_id,
        STRFTIME(CAST(tanggal_daftar AS DATE), '%Y-%m') AS cohort_bulan
    FROM pelanggan
),
aktivitas_pelanggan AS (
    SELECT 
        pelanggan_id,
        SUM(CASE WHEN status = 'selesai' THEN total ELSE 0 END) AS revenue_selesai
    FROM pesanan
    GROUP BY pelanggan_id
)
SELECT 
    cp.cohort_bulan,
    COUNT(cp.pelanggan_id) AS jumlah_pelanggan,
    COUNT(ap.pelanggan_id) AS pelanggan_yang_beli,
    COALESCE(SUM(ap.revenue_selesai), 0) AS total_revenue
FROM cohort_pelanggan cp
LEFT JOIN aktivitas_pelanggan ap ON cp.pelanggan_id = ap.pelanggan_id
GROUP BY cp.cohort_bulan
ORDER BY cp.cohort_bulan ASC;
