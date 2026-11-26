/*
 * Business Case : User Engagement Lifecycle Span (First vs. Last Activity)
 * Stakeholder   : Product Analytics Team
 * Domain Schema : SaaSKu Subscription Platform (aktivitas)
 * SQL Concepts  : FIRST_VALUE(), LAST_VALUE() with UNBOUNDED FOLLOWING, DATEDIFF
 * Key Logic     : Explicitly sets the window frame to UNBOUNDED PRECEDING AND
 *                 UNBOUNDED FOLLOWING so LAST_VALUE() captures the true final event
 *                 per user rather than stopping at the current row.
 */

WITH rentang_aktivitas AS (
    SELECT 
        pengguna_id,
        FIRST_VALUE(tanggal_aktivitas) OVER (
            PARTITION BY pengguna_id 
            ORDER BY tanggal_aktivitas::DATE ASC
            ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
        ) AS aktivitas_pertama,
        LAST_VALUE(tanggal_aktivitas) OVER (
            PARTITION BY pengguna_id 
            ORDER BY tanggal_aktivitas::DATE ASC
            ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
        ) AS aktivitas_terakhir
    FROM aktivitas
)
SELECT DISTINCT
    pengguna_id,
    aktivitas_pertama,
    aktivitas_terakhir,
    DATEDIFF('day', aktivitas_pertama::DATE, aktivitas_terakhir::DATE) AS span_hari
FROM rentang_aktivitas
ORDER BY span_hari DESC;
