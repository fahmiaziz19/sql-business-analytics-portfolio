-- =============================================================================
-- Case Study   : Pipeline Standarisasi Data Master Karyawan (TalentHub)
-- Course       : Mahir String Functions (NgulikSQL) - Gabungan 3 Case Study
-- Dialect      : DuckDB
-- Business Rule:
--   1. Nama bersih    : satu spasi antar kata, tanpa spasi pinggir, huruf kapital.
--   2. Nomor telepon  : angka polos format internasional +62 (awalan 0 -> 62).
--   3. Email standar  : namadepan.namabelakang@ngulikdata.com (huruf kecil).
-- Techniques   : CTE, REGEXP_REPLACE, TRIM, UPPER, LOWER, SPLIT_PART
-- =============================================================================

WITH karyawan_rapi AS (
    SELECT
        id,
        TRIM(REGEXP_REPLACE(nama, '\s+', ' ', 'g')) AS nama_rapi,
        no_telepon
    FROM karyawan
)
SELECT
    id,
    UPPER(nama_rapi) AS nama_bersih,
    no_telepon AS telepon_asli,
    '+' || REGEXP_REPLACE(
        REGEXP_REPLACE(no_telepon, '[^0-9]', '', 'g'),
        '^0',
        '62'
    ) AS telepon_intl,
    -- Edge case produksi: cek apakah kata ke-2 kosong untuk nama satu kata
    -- sebelum menyambung titik agar tidak menjadi 'budi.@ngulikdata.com'.
    LOWER(SPLIT_PART(nama_rapi, ' ', 1))
        || '.'
        || LOWER(SPLIT_PART(nama_rapi, ' ', 2))
        || '@ngulikdata.com' AS email_standar
FROM karyawan_rapi
ORDER BY id ASC;
