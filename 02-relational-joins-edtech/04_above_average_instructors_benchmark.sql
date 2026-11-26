/*
 * Business Case : Above-Average Instructor Rating Benchmark
 * Stakeholder   : Head of People
 * Domain Schema : EdTech Platform (instruktur, kursus, review)
 * SQL Concepts  : Derived Benchmark Table, CROSS JOIN, HAVING Comparison
 * Key Logic     : Computes the global platform review average as a single-row derived
 *                 table and attaches it via CROSS JOIN to filter instructors whose
 *                 average rating outperforms the platform benchmark.
 */

SELECT 
    i.nama,
    ROUND(AVG(r.rating), 1) AS rata_rata_rating,
    ROUND(plat.avg_platform, 1) AS rata_rata_platform
FROM instruktur i
JOIN kursus k ON i.id = k.instruktur_id
JOIN review r ON k.id = r.kursus_id
CROSS JOIN (
    SELECT AVG(rating) AS avg_platform
    FROM review
) plat
GROUP BY i.id, i.nama, plat.avg_platform
HAVING AVG(r.rating) > plat.avg_platform
ORDER BY rata_rata_rating DESC;
