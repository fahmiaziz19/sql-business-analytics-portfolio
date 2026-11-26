/*
 * Business Case : Top 3 Most Active Power Users per Month
 * Stakeholder   : VP of Product (User Rewards & Advocacy Program)
 * Domain Schema : SaaSKu Subscription Platform (aktivitas, pengguna)
 * SQL Concepts  : ROW_NUMBER() Partitioned Ranking, Alphabetical Tie-Breaking
 * Key Logic     : Aggregates monthly event counts per user, assigns deterministic
 *                 monthly ranks breaking ties alphabetically by user name, and filters
 *                 to the top 3 power users per calendar month.
 */

WITH aktivitas_bulanan AS (
    SELECT 
        STRFTIME(a.tanggal_aktivitas::DATE, '%Y-%m') AS bulan,
        u.id AS pengguna_id,
        u.nama,
        COUNT(a.id) AS jumlah_aktivitas
    FROM aktivitas a
    JOIN pengguna u ON a.pengguna_id = u.id
    GROUP BY STRFTIME(a.tanggal_aktivitas::DATE, '%Y-%m'), u.id, u.nama
),
ranked_users AS (
    SELECT 
        bulan,
        nama,
        jumlah_aktivitas,
        ROW_NUMBER() OVER (
            PARTITION BY bulan 
            ORDER BY jumlah_aktivitas DESC, nama ASC
        ) AS rank_bulan
    FROM aktivitas_bulanan
)
SELECT 
    bulan,
    nama,
    jumlah_aktivitas,
    rank_bulan
FROM ranked_users
WHERE rank_bulan <= 3
ORDER BY bulan ASC, rank_bulan ASC;
