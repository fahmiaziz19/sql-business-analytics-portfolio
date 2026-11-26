/*
 * Business Case : Inter-Payment Billing Gap & Early Churn Risk Detection
 * Stakeholder   : Customer Retention Team
 * Domain Schema : SaaSKu Subscription Platform (pembayaran, pengguna)
 * SQL Concepts  : Partitioned LAG(), Date Casting (::DATE), DATEDIFF, Multi-CTE
 * Key Logic     : Partitions payment history per user ordered chronologically to
 *                 capture prior payment dates and calculate inter-payment intervals
 *                 in days, surfacing lapsed accounts (>60 days gap) for outreach.
 */

WITH riwayat_bayar AS (
    SELECT 
        u.id AS pengguna_id,
        u.nama,
        u.kota,
        p.tanggal_bayar,
        LAG(p.tanggal_bayar) OVER (
            PARTITION BY u.id 
            ORDER BY p.tanggal_bayar::DATE ASC
        ) AS tanggal_bayar_lalu
    FROM pembayaran p
    JOIN pengguna u ON p.pengguna_id = u.id
),
hitung_gap AS (
    SELECT 
        pengguna_id,
        nama,
        kota,
        tanggal_bayar,
        tanggal_bayar_lalu,
        DATEDIFF('day', tanggal_bayar_lalu::DATE, tanggal_bayar::DATE) AS gap_hari
    FROM riwayat_bayar
)
SELECT 
    pengguna_id,
    nama,
    kota,
    tanggal_bayar,
    tanggal_bayar_lalu,
    gap_hari
FROM hitung_gap
WHERE gap_hari IS NOT NULL
ORDER BY gap_hari DESC;
