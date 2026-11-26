/*
 * Business Case : Doctor Workload & Severe Case Mix Analysis
 * Stakeholder   : Operations Manager (Weekly Operational Dashboard)
 * Domain Schema : Hospital Operations (dokter, kunjungan)
 * SQL Concepts  : LEFT JOIN, Conditional COUNT, NULLIF, COALESCE, Multi-Tier CASE
 * Key Logic     : Preserves doctors with zero visits via LEFT JOIN; uses NULLIF to
 *                 avoid division-by-zero and wraps the percentage in COALESCE(..., 0).
 */

SELECT 
    d.nama,
    d.spesialisasi,
    COUNT(k.id) AS total,
    COUNT(CASE WHEN k.tipe_kunjungan = 'Rawat Inap' THEN 1 END) AS rawat_inap,
    COUNT(CASE WHEN k.tipe_kunjungan = 'IGD' THEN 1 END) AS igd,
    COALESCE(
        ROUND(
            100.0 * COUNT(CASE WHEN k.tipe_kunjungan IN ('Rawat Inap', 'IGD') THEN 1 END)
            / NULLIF(COUNT(k.id), 0),
        1),
    0) AS persen_inap_igd,
    CASE 
        WHEN COUNT(k.id) >= 8 THEN 'Sangat Sibuk'
        WHEN COUNT(k.id) >= 4 THEN 'Sibuk'
        WHEN COUNT(k.id) >= 1 THEN 'Normal'
        ELSE 'Belum Ada Pasien'
    END AS status_beban
FROM dokter d
LEFT JOIN kunjungan k ON d.id = k.dokter_id
GROUP BY d.id, d.nama, d.spesialisasi
ORDER BY total DESC, d.nama ASC;
