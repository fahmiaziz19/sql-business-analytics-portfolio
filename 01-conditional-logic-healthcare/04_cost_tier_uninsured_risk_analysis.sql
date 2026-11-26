/*
 * Business Case : Billing Tier Breakdown & Uninsured Self-Pay Credit Risk
 * Stakeholder   : Finance Director (CFO)
 * Domain Schema : Hospital Operations (kunjungan, pasien)
 * SQL Concepts  : Value Bucketing, GROUP BY 1, Conditional Aggregation, NULLIF
 * Key Logic     : Segments visits into 4 billing tiers and isolates revenue borne
 *                 by uninsured self-pay patients (no_asuransi IS NULL) to quantify
 *                 bad-debt / delinquency exposure per tier.
 */

SELECT 
    CASE 
        WHEN k.biaya = 0 THEN 'Gratis'
        WHEN k.biaya < 1000000 THEN 'Kecil'
        WHEN k.biaya < 10000000 THEN 'Menengah'
        ELSE 'Besar'
    END AS tier,
    COUNT(k.id) AS jml,
    SUM(k.biaya) AS total,
    COUNT(CASE WHEN p.no_asuransi IS NULL THEN 1 END) AS jml_mandiri,
    SUM(CASE WHEN p.no_asuransi IS NULL THEN k.biaya ELSE 0 END) AS revenue_mandiri,
    ROUND(
        100.0 * SUM(CASE WHEN p.no_asuransi IS NULL THEN k.biaya ELSE 0 END)
        / NULLIF(SUM(k.biaya), 0),
    1) AS persen_mandiri
FROM kunjungan k
JOIN pasien p ON k.pasien_id = p.id
GROUP BY 1
ORDER BY total DESC;
