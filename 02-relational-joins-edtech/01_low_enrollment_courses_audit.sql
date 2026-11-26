/*
 * Business Case : Underperforming & Zero-Enrollment Course Catalog Audit
 * Stakeholder   : Head of Academics
 * Domain Schema : EdTech Platform (kursus, instruktur, pendaftaran)
 * SQL Concepts  : Multi-Table LEFT JOIN, COALESCE, HAVING Post-Aggregation Filter
 * Key Logic     : Retains courses with zero registrations via LEFT JOIN from kursus
 *                 to pendaftaran and filters courses below the 2-student threshold
 *                 for curriculum revamp or retirement.
 */

SELECT 
    k.judul,
    i.nama AS pengajar,
    k.is_aktif,
    COUNT(pd.id) AS jumlah_pendaftaran
FROM kursus k
JOIN instruktur i ON k.instruktur_id = i.id
LEFT JOIN pendaftaran pd ON k.id = pd.kursus_id
GROUP BY k.id, k.judul, i.nama, k.is_aktif
HAVING COUNT(pd.id) < 2
ORDER BY jumlah_pendaftaran ASC, k.judul ASC;
