/*
 * Business Case : Comprehensive Instructor Performance Scorecard
 * Stakeholder   : Head of People & Academic Quality
 * Domain Schema : EdTech Platform (instruktur, kursus, pendaftaran, review)
 * SQL Concepts  : Anti-Fan-Out Pre-Aggregation CTEs, LEFT JOIN, COALESCE
 * Key Logic     : Aggregates enrollments and review ratings at the course level
 *                 separately before joining to instructors so multi-review courses
 *                 do not multiply valid student enrollment counts.
 */

WITH enrollment_per_kursus AS (
    SELECT 
        kursus_id,
        COUNT(id) AS valid_enrollments
    FROM pendaftaran
    WHERE status <> 'batal'
    GROUP BY kursus_id
),
rating_per_kursus AS (
    SELECT 
        kursus_id,
        SUM(rating) AS total_rating_score,
        COUNT(id) AS total_reviews
    FROM review
    GROUP BY kursus_id
)
SELECT 
    i.nama,
    COUNT(k.id) AS jumlah_kursus,
    COALESCE(SUM(ep.valid_enrollments), 0) AS total_mahasiswa,
    ROUND(
        SUM(rp.total_rating_score) * 1.0 / NULLIF(SUM(rp.total_reviews), 0),
    1) AS rata_rata_rating
FROM instruktur i
LEFT JOIN kursus k ON i.id = k.instruktur_id
LEFT JOIN enrollment_per_kursus ep ON k.id = ep.kursus_id
LEFT JOIN rating_per_kursus rp ON k.id = rp.kursus_id
GROUP BY i.id, i.nama
ORDER BY total_mahasiswa DESC;
