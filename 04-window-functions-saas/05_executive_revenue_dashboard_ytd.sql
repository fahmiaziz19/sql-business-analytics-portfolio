/*
 * Business Case : Multi-Metric Executive Monthly Revenue & Peak Tracking Dashboard
 * Stakeholder   : Chief Executive Officer (CEO)
 * Domain Schema : SaaSKu Subscription Platform (pembayaran)
 * SQL Concepts  : Running SUM(), LAG() MoM Growth, Running MAX() High-Water Mark
 * Key Logic     : Combines five executive time-series metrics in a single pass:
 *                 monthly revenue, YTD cumulative revenue, prior-month revenue,
 *                 MoM percentage growth, and running all-time monthly peak revenue.
 */

WITH revenue_bulanan AS (
    SELECT 
        STRFTIME(tanggal_bayar::DATE, '%Y-%m') AS bulan,
        SUM(jumlah) AS revenue
    FROM pembayaran
    GROUP BY STRFTIME(tanggal_bayar::DATE, '%Y-%m')
)
SELECT 
    bulan,
    revenue,
    SUM(revenue) OVER (ORDER BY bulan ASC) AS revenue_kumulatif,
    LAG(revenue) OVER (ORDER BY bulan ASC) AS revenue_lalu,
    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY bulan ASC)) * 100.0
        / LAG(revenue) OVER (ORDER BY bulan ASC),
    2) AS growth_persen,
    MAX(revenue) OVER (ORDER BY bulan ASC) AS rekor_tertinggi
FROM revenue_bulanan
ORDER BY bulan ASC;
