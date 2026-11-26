/*
 * Business Case : Monthly Recurring Revenue (MRR) MoM Growth & 3-Month Moving Average
 * Stakeholder   : Chief Financial Officer (CFO)
 * Domain Schema : SaaSKu Subscription Platform (pembayaran)
 * SQL Concepts  : LAG(), Bounded Window Frame (ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)
 * Key Logic     : Aggregates monthly cash collections in a CTE, then uses LAG() for
 *                 month-over-month growth percentage and a 3-period rolling window
 *                 to smooth short-term revenue volatility.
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
    LAG(revenue) OVER (ORDER BY bulan ASC) AS revenue_lalu,
    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY bulan ASC)) * 100.0
        / LAG(revenue) OVER (ORDER BY bulan ASC),
    2) AS growth_persen,
    ROUND(
        AVG(revenue) OVER (
            ORDER BY bulan ASC 
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        )
    ) AS moving_avg_3bln
FROM revenue_bulanan
ORDER BY bulan ASC;
