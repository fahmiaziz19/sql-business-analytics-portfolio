-- =============================================================================
-- Case Study   : Laporan Rekap & Parsing Profil Pelamar (TalentHub)
-- Course       : Mahir String Functions (NgulikSQL)
-- Dialect      : DuckDB (STRING_SPLIT & LEN; di PostgreSQL: STRING_TO_ARRAY & ARRAY_LENGTH)
-- Business Rule: Ekstrak nama bersih, skill utama, domain email, dan total
--                jumlah skill dari kolom teks dipisah koma.
-- Techniques   : TRIM, SPLIT_PART, LOWER, STRING_SPLIT, LEN, Defensive NULL Guard
-- =============================================================================

SELECT
    TRIM(nama_pelamar) AS nama,
    TRIM(SPLIT_PART(skills, ',', 1)) AS skill_utama,
    LOWER(SPLIT_PART(TRIM(email), '@', 2)) AS domain,
    CASE
        WHEN NULLIF(TRIM(skills), '') IS NULL THEN 0
        ELSE LEN(STRING_SPLIT(TRIM(skills), ','))
    END AS jumlah_skill
FROM lamaran
ORDER BY id ASC;
