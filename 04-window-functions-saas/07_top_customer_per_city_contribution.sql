/*
 * Business Case : Top-Spending Customer per City & Local Market Revenue Share
 * Stakeholder   : Chief Executive Officer (CEO)
 * Domain Schema : SaaSKu Subscription Platform (pembayaran, pengguna)
 * SQL Concepts  : ROW_NUMBER() & SUM() Partitioned by City
 * Key Logic     : Computes cumulative spend per user, then uses partitioned window
 *                 functions to simultaneously identify each city's #1 customer and
 *                 their percentage share of total city revenue.
 */

WITH bayar_per_pengguna AS (
    SELECT 
        u.id AS pengguna_id,
        u.kota,
        u.nama,
        SUM(p.jumlah) AS total_bayar
    FROM pembayaran p
    JOIN pengguna u ON p.pengguna_id = u.id
    GROUP BY u.id, u.kota, u.nama
),
analisis_kota AS (
    SELECT 
        kota,
        nama,
        total_bayar,
        SUM(total_bayar) OVER (PARTITION BY kota) AS total_kota,
        ROW_NUMBER() OVER (
            PARTITION BY kota 
            ORDER BY total_bayar DESC, nama ASC
        ) AS rn
    FROM bayar_per_pengguna
)
SELECT 
    kota,
    nama,
    total_bayar,
    total_kota,
    ROUND(total_bayar * 100.0 / total_kota, 2) AS persen_dari_kota
FROM analisis_kota
WHERE rn = 1
ORDER BY total_bayar DESC;
