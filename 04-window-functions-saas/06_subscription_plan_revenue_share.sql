/*
 * Business Case : Subscription Tier Revenue Ranking & Grand-Total Share
 * Stakeholder   : VP of Sales (Pricing & Packaging Strategy)
 * Domain Schema : SaaSKu Subscription Platform (pembayaran, langganan)
 * SQL Concepts  : RANK() OVER (...), Grand-Total Window SUM() OVER ()
 * Key Logic     : Joins payments to subscription plans to evaluate revenue contribution
 *                 per pricing tier against total company revenue using an unpartitioned
 *                 window SUM().
 */

WITH revenue_per_plan AS (
    SELECT 
        l.plan,
        SUM(p.jumlah) AS total_revenue
    FROM pembayaran p
    JOIN langganan l ON p.langganan_id = l.id
    GROUP BY l.plan
)
SELECT 
    plan,
    total_revenue,
    RANK() OVER (ORDER BY total_revenue DESC) AS ranking,
    ROUND(total_revenue * 100.0 / SUM(total_revenue) OVER (), 2) AS persen_revenue
FROM revenue_per_plan
ORDER BY ranking ASC;
