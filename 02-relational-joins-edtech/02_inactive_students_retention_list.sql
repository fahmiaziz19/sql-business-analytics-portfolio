/*
 * Business Case : Dormant Registered Students Re-Engagement List
 * Stakeholder   : Head of Academics & Lifecycle Marketing
 * Domain Schema : EdTech Platform (mahasiswa, pendaftaran)
 * SQL Concepts  : Anti-Join Pattern (LEFT JOIN ... IS NULL), Date Casting & DATEDIFF
 * Key Logic     : Isolates registered students who have never enrolled in any course
 *                 and ranks them by tenure since registration up to '2025-04-15'.
 */

SELECT 
    m.nama,
    m.email,
    m.kota,
    DATEDIFF('day', CAST(m.tanggal_daftar AS DATE), CAST('2025-04-15' AS DATE)) AS hari_sejak_daftar
FROM mahasiswa m
LEFT JOIN pendaftaran pd ON m.id = pd.mahasiswa_id
WHERE pd.id IS NULL
ORDER BY hari_sejak_daftar DESC;
