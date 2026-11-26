/*
 * Business Case : Monthly Revenue Trend Matrix by Visit Type (Jan–Apr 2025)
 * Stakeholder   : Finance Director (CFO)
 * Domain Schema : Hospital Operations (kunjungan)
 * SQL Concepts  : Manual Pivoting via Conditional SUM, String Prefix Matching (LIKE)
 * Key Logic     : Transforms longitudinal visit records into a wide executive pivot
 *                 table across months and evaluates Feb-to-Mar revenue momentum
 *                 (excluding partial April data from MoM trend comparison).
 */

SELECT 
    tipe_kunjungan,
    SUM(CASE WHEN tanggal_kunjungan LIKE '2025-01%' THEN biaya ELSE 0 END) AS jan,
    SUM(CASE WHEN tanggal_kunjungan LIKE '2025-02%' THEN biaya ELSE 0 END) AS feb,
    SUM(CASE WHEN tanggal_kunjungan LIKE '2025-03%' THEN biaya ELSE 0 END) AS mar,
    SUM(CASE WHEN tanggal_kunjungan LIKE '2025-04%' THEN biaya ELSE 0 END) AS apr,
    SUM(biaya) AS total,
    CASE 
        WHEN SUM(CASE WHEN tanggal_kunjungan LIKE '2025-03%' THEN biaya ELSE 0 END) >
             SUM(CASE WHEN tanggal_kunjungan LIKE '2025-02%' THEN biaya ELSE 0 END) THEN 'Naik'
        WHEN SUM(CASE WHEN tanggal_kunjungan LIKE '2025-03%' THEN biaya ELSE 0 END) <
             SUM(CASE WHEN tanggal_kunjungan LIKE '2025-02%' THEN biaya ELSE 0 END) THEN 'Turun'
        ELSE 'Stabil'
    END AS tren_feb_ke_mar
FROM kunjungan
GROUP BY tipe_kunjungan
ORDER BY total DESC;
