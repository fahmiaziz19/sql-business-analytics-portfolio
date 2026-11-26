/*
 * Business Case : Patient Profiling & Next-Best-Program Assignment
 * Stakeholder   : Patient Services & CRM Team
 * Domain Schema : Hospital Operations (pasien, kunjungan)
 * SQL Concepts  : Multi-Rule Priority CASE Combining Row Attributes & Aggregates
 * Key Logic     : Classifies insurance coverage, visit frequency, and cumulative spend
 *                 per patient, then applies hierarchical business rules to assign
 *                 each patient to the highest-impact care or financial program.
 */

SELECT 
    p.nama,
    CASE 
        WHEN p.no_asuransi IS NULL THEN 'Mandiri'
        WHEN p.no_asuransi LIKE 'BPJS%' THEN 'BPJS'
        ELSE 'Asuransi Swasta'
    END AS jaminan,
    COUNT(k.id) AS jml_kunjungan,
    SUM(k.biaya) AS total_biaya,
    CASE 
        WHEN COUNT(k.id) >= 3 THEN 'Pasien Sering'
        WHEN COUNT(k.id) = 2 THEN 'Pasien Berulang'
        ELSE 'Pasien Sekali'
    END AS frekuensi,
    CASE 
        WHEN COUNT(k.id) >= 2 AND SUM(k.biaya) >= 10000000 THEN 'Program Pasien Kronis'
        WHEN COUNT(k.id) >= 2 THEN 'Program Loyalitas'
        WHEN p.no_asuransi IS NULL THEN 'Edukasi Asuransi'
        ELSE 'Reguler'
    END AS program
FROM pasien p
JOIN kunjungan k ON p.id = k.pasien_id
GROUP BY p.id, p.nama, p.no_asuransi
ORDER BY total_biaya DESC, p.nama ASC;
