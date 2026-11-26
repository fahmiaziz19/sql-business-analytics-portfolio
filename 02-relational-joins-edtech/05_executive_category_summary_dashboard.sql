/*
 * Business Case : Executive Category Summary Dashboard (Fan-Out Safe)
 * Stakeholder   : Chief Executive Officer (Board Meeting)
 * Domain Schema : EdTech Platform (kategori_kursus, kursus, pendaftaran, review)
 * SQL Concepts  : Multi-CTE Fan-Out Prevention, COUNT(DISTINCT ...), LEFT JOIN
 * Key Logic     : Separates enrollment/revenue aggregation from review aggregation
 *                 at the category grain so categories with zero courses (e.g., Desain)
 *                 remain visible without Cartesian multiplication between reviews and orders.
 */

WITH kategori_kursus_agg AS (
    SELECT 
        kategori_id,
        COUNT(id) AS jumlah_kursus
    FROM kursus
    GROUP BY kategori_id
),
kategori_penjualan_agg AS (
    SELECT 
        k.kategori_id,
        COUNT(pd.id) AS total_pendaftaran,
        SUM(k.harga) AS total_revenue,
        COUNT(DISTINCT pd.mahasiswa_id) AS mahasiswa_unik
    FROM kursus k
    JOIN pendaftaran pd ON k.id = pd.kursus_id
    WHERE pd.status <> 'batal'
    GROUP BY k.kategori_id
),
kategori_review_agg AS (
    SELECT 
        k.kategori_id,
        ROUND(AVG(r.rating), 1) AS rata_rata_rating
    FROM kursus k
    JOIN review r ON k.id = r.kursus_id
    GROUP BY k.kategori_id
)
SELECT 
    kk.nama_kategori,
    COALESCE(kka.jumlah_kursus, 0) AS jumlah_kursus,
    COALESCE(kpa.total_pendaftaran, 0) AS total_pendaftaran,
    COALESCE(kpa.total_revenue, 0) AS total_revenue,
    kra.rata_rata_rating,
    COALESCE(kpa.mahasiswa_unik, 0) AS mahasiswa_unik
FROM kategori_kursus kk
LEFT JOIN kategori_kursus_agg kka ON kk.id = kka.kategori_id
LEFT JOIN kategori_penjualan_agg kpa ON kk.id = kpa.kategori_id
LEFT JOIN kategori_review_agg kra ON kk.id = kra.kategori_id
ORDER BY total_revenue DESC;
