/*
 * Business Case : Multi-Tier Seller Referral Chain & Depth Mapping
 * Stakeholder   : Marketplace Partnerships Team
 * Domain Schema : NusaBeli E-Commerce (penjual)
 * SQL Concepts  : WITH RECURSIVE, Type-Safe NULL Casting, Self-Referencing Hierarchy
 * Key Logic     : Anchors at root sellers (referrer_id IS NULL) at depth 0 and
 *                 recursively traverses downstream referrals while carrying the
 *                 direct referrer's name forward at each tier.
 */

WITH RECURSIVE referral_chain AS (
    SELECT 
        id,
        nama AS nama_penjual,
        kota,
        0 AS level_referral,
        CAST(NULL AS TEXT) AS direferensikan_oleh
    FROM penjual
    WHERE referrer_id IS NULL

    UNION ALL

    SELECT 
        pj.id,
        pj.nama AS nama_penjual,
        pj.kota,
        rc.level_referral + 1,
        rc.nama_penjual AS direferensikan_oleh
    FROM penjual pj
    JOIN referral_chain rc ON pj.referrer_id = rc.id
)
SELECT 
    nama_penjual,
    kota,
    level_referral,
    direferensikan_oleh
FROM referral_chain
ORDER BY level_referral ASC, nama_penjual ASC;
