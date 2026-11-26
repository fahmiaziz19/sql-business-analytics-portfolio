/*
 * Business Case : Emergency Room (IGD) Post-Visit Follow-Up Priority Queue
 * Stakeholder   : Patient Care & ER Follow-Up Team
 * Domain Schema : Hospital Operations (kunjungan, pasien)
 * SQL Concepts  : Compound Boolean Logic (AND/OR), COALESCE, Custom CASE Ordering
 * Key Logic     : Flags high-risk vulnerable demographics (elderly >= 60 or toddlers <= 5)
 *                 in critical triage (levels 1-2) for immediate same-day outreach,
 *                 while exposing uninsured self-pay patients via COALESCE.
 */

SELECT 
    k.id,
    p.nama AS pasien,
    p.umur,
    CASE 
        WHEN k.triase_level IN (1, 2) THEN 'Kritis'
        WHEN k.triase_level = 3 THEN 'Mendesak'
        ELSE 'Stabil'
    END AS kondisi,
    CASE 
        WHEN k.triase_level IN (1, 2) AND (p.umur >= 60 OR p.umur <= 5) THEN 'Hari Ini'
        WHEN k.triase_level IN (1, 2) THEN 'Maks 3 Hari'
        WHEN k.triase_level = 3 THEN 'Maks 7 Hari'
        ELSE 'Kontrol Biasa'
    END AS jadwal_followup,
    COALESCE(p.no_asuransi, 'Bayar Mandiri') AS jaminan
FROM kunjungan k
JOIN pasien p ON k.pasien_id = p.id
WHERE k.tipe_kunjungan = 'IGD'
ORDER BY 
    CASE 
        WHEN k.triase_level IN (1, 2) AND (p.umur >= 60 OR p.umur <= 5) THEN 1
        WHEN k.triase_level IN (1, 2) THEN 2
        WHEN k.triase_level = 3 THEN 3
        ELSE 4
    END ASC,
    k.id ASC;
