-- =============================================================================
-- Case Study   : Refactor Laporan Mingguan Cabang - Minggu 1 (KopiNusa)
-- Course       : Mahir Query Best Practice (NgulikSQL)
-- Dialect      : DuckDB
--
-- Aturan Bisnis:
--   * Periode: 1-7 Januari 2025, hanya pesanan berstatus 'selesai'.
--   * Pesanan dengan voucher diskon > 20% dikecualikan (ditanggung pusat);
--     pesanan tanpa voucher tetap dihitung.
--   * Pembayaran dapat split payment (1 pesanan -> banyak pembayaran).
--   * Ulasan dapat terduplikasi/direvisi; hanya ulasan terakhir yang dihitung
--     (urut dikirim_pada DESC, tie-break id DESC), termasuk jika rating NULL.
--   * Seluruh cabang (6 cabang) wajib tampil, termasuk yang belum bertransaksi.
--
-- Perbaikan atas 4 Silent Bugs pada Query Legacy:
--   1. WHERE v.diskon_persen <= 20 membuang pesanan tanpa voucher & cabang kosong
--      -> dipindahkan ke staging dengan COALESCE(v.diskon_persen, 0) <= 20.
--   2. COUNT(*) setelah LEFT JOIN menghasilkan 1 pada cabang kosong (Renon)
--      -> diganti COUNT(pl.pesanan_id).
--   3. Fan-out akibat JOIN pembayaran x ulasan secara bersamaan
--      -> kedua tabel diringkas dulu ke grain pesanan sebelum digabung.
--   4. Ulasan belum di-dedup sehingga revisi lama ikut masuk AVG(rating)
--      -> diambil baris terbaru per pesanan via ROW_NUMBER().
-- =============================================================================

WITH
-- 1. STAGING: tetapkan aturan bisnis & kunci grain per pesanan
pesanan_minggu AS (
    SELECT
        ps.id AS pesanan_id,
        ps.cabang_id
    FROM pesanan ps
    LEFT JOIN voucher v ON v.id = ps.voucher_id
    WHERE ps.status = 'selesai'
      AND ps.tanggal BETWEEN DATE '2025-01-01' AND DATE '2025-01-07'
      AND COALESCE(v.diskon_persen, 0) <= 20
),
bayar_per_pesanan AS (
    SELECT
        pesanan_id,
        SUM(jumlah) AS total_bayar
    FROM pembayaran
    GROUP BY pesanan_id
),
ulasan_terakhir AS (
    SELECT
        pesanan_id,
        rating
    FROM (
        SELECT
            pesanan_id,
            rating,
            ROW_NUMBER() OVER (
                PARTITION BY pesanan_id
                ORDER BY dikirim_pada DESC, id DESC
            ) AS rn
        FROM ulasan
    ) AS u
    WHERE u.rn = 1
),

-- 2. INTERMEDIATE: gabungkan semua metrik anak pada grain 1:1 per pesanan
pesanan_lengkap AS (
    SELECT
        pm.pesanan_id,
        pm.cabang_id,
        bp.total_bayar,
        ut.rating
    FROM pesanan_minggu pm
    LEFT JOIN bayar_per_pesanan bp ON bp.pesanan_id = pm.pesanan_id
    LEFT JOIN ulasan_terakhir ut ON ut.pesanan_id = pm.pesanan_id
),

-- 3. FINAL: agregasi ke grain 1 baris per cabang
laporan_cabang AS (
    SELECT
        c.nama_cabang,
        COUNT(pl.pesanan_id) AS jumlah_pesanan,
        COALESCE(SUM(pl.total_bayar), 0) AS total_dibayar,
        ROUND(AVG(pl.rating), 2) AS rata_rating
    FROM cabang c
    LEFT JOIN pesanan_lengkap pl ON pl.cabang_id = c.id
    GROUP BY c.id, c.nama_cabang
)
SELECT
    nama_cabang,
    jumlah_pesanan,
    total_dibayar,
    rata_rating
FROM laporan_cabang
ORDER BY nama_cabang ASC;

-- Sanity check (jalankan terpisah untuk rekonsiliasi angka):
-- 1. Jumlah baris hasil akhir == SELECT COUNT(*) FROM cabang;
-- 2. SUM(jumlah_pesanan)      == SELECT COUNT(*) FROM pesanan_minggu;
-- 3. SUM(total_dibayar)       == total pembayaran untuk pesanan_id di pesanan_minggu.
