/*
 * Business Case : Executive Demographic Summary & Policy Recommendations
 * Stakeholder   : Hospital Board of Directors
 * Domain Schema : Hospital Operations (kunjungan, pasien)
 * SQL Concepts  : Demographic Bucketing, AVG(NULLIF(biaya, 0)), Unrounded Threshold Logic
 * Key Logic     : Excludes subsidized zero-cost visits from average paid ticket calculations
 *                 and evaluates unrounded severity/self-pay ratios to trigger strategic
 *                 preventive care or insurance literacy interventions.
 */

SELECT 
    CASE 
        WHEN p.umur <= 12 THEN 'Anak'
        WHEN p.umur <= 17 THEN 'Remaja'
        WHEN p.umur <= 59 THEN 'Dewasa'
        ELSE 'Lansia'
    END AS kelompok_umur,
    COUNT(k.id) AS jml_kunjungan,
    SUM(k.biaya) AS total_revenue,
    ROUND(AVG(NULLIF(k.biaya, 0)), 0) AS rata_biaya_berbayar,
    ROUND(
        100.0 * COUNT(CASE WHEN k.tipe_kunjungan IN ('Rawat Inap', 'IGD') THEN 1 END)
        / NULLIF(COUNT(k.id), 0),
    1) AS persen_inap_igd,
    ROUND(
        100.0 * COUNT(CASE WHEN p.no_asuransi IS NULL THEN 1 END)
        / NULLIF(COUNT(k.id), 0),
    1) AS persen_mandiri,
    CASE 
        WHEN (100.0 * COUNT(CASE WHEN k.tipe_kunjungan IN ('Rawat Inap', 'IGD') THEN 1 END)
              / NULLIF(COUNT(k.id), 0)) >= 50 THEN 'Program Pencegahan'
        WHEN (100.0 * COUNT(CASE WHEN p.no_asuransi IS NULL THEN 1 END)
              / NULLIF(COUNT(k.id), 0)) >= 25 THEN 'Edukasi Asuransi'
        ELSE 'Pertahankan Layanan'
    END AS rekomendasi
FROM kunjungan k
JOIN pasien p ON k.pasien_id = p.id
GROUP BY 1
ORDER BY total_revenue DESC;
