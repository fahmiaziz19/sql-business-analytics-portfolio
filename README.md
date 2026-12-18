# SQL Business Analytics Portfolio

A curated collection of **33 production-style SQL analytical queries** solving real-world operational, financial, growth, retention, data quality, and reconciliation business problems across eight distinct relational database schemas (**Healthcare Operations**, **EdTech Platform**, **E-Commerce Marketplace**, **B2B SaaS**, **Travel & Hospitality**, **HR & Talent Acquisition**, **Multi-Branch Retail**, and **F&B Cafe Chain**).

Designed with a focus on **query modularity, grain accuracy (fan-out prevention), defensive null handling, data standardization, and executive-ready KPI reporting**.

---

## Repository Structure

```text
sql-business-analytics-portfolio/
├── README.md
├── .gitignore
├── 01-conditional-logic-healthcare/
│   ├── 01_doctor_workload_severity_mix.sql
│   ├── 02_er_followup_priority_queue.sql
│   ├── 03_monthly_revenue_pivot_by_visit_type.sql
│   ├── 04_cost_tier_uninsured_risk_analysis.sql
│   ├── 05_patient_ltv_program_segmentation.sql
│   └── 06_age_group_executive_summary.sql
├── 02-relational-joins-edtech/
│   ├── 01_low_enrollment_courses_audit.sql
│   ├── 02_inactive_students_retention_list.sql
│   ├── 03_instructor_performance_scorecard.sql
│   ├── 04_above_average_instructors_benchmark.sql
│   └── 05_executive_category_summary_dashboard.sql
├── 03-ctes-hierarchical-marketplace/
│   ├── 01_seller_referral_hierarchy_recursive.sql
│   ├── 02_root_category_revenue_recursive.sql
│   ├── 03_top_selling_product_per_leaf_category.sql
│   ├── 04_overstocked_slow_moving_inventory.sql
│   ├── 05_customer_acquisition_cohort_analysis.sql
│   ├── 06_seller_quarterly_scorecard.sql
│   └── 07_ceo_marketplace_executive_snapshot.sql
├── 04-window-functions-saas/
│   ├── 01_mom_revenue_growth_and_moving_avg.sql
│   ├── 02_payment_gap_churn_risk_detection.sql
│   ├── 03_user_activity_lifecycle_span.sql
│   ├── 04_monthly_top_active_users_ranking.sql
│   ├── 05_executive_revenue_dashboard_ytd.sql
│   ├── 06_subscription_plan_revenue_share.sql
│   └── 07_top_customer_per_city_contribution.sql
├── 05-date-time/
│   ├── 01_monthly_executive_summary.sql
│   └── 02_monthly_booking_lead_time.sql
├── 06-string-functions/
│   ├── 01_employee_master_data_cleaning.sql
│   └── 02_applicant_skill_parsing_report.sql
├── 07-set-operations/
│   ├── 01_february_reconciliation_audit.sql
│   └── 02_product_expansion_recommendation.sql
└── 08-query-best-practice/
    ├── 01_weekly_branch_report_refactored.sql
    └── 02_week1_target_achievement.sql
```

---

## Domain Schemas & Business Context

| Folder | Business Domain | Core Tables | Primary Analytical Focus |
| :--- | :--- | :--- | :--- |
| `01-conditional-logic-healthcare` | **Hospital & ER Operations** | `pasien`, `dokter`, `kunjungan`, `diagnosa` | Triage prioritization, doctor utilization, manual revenue pivoting, self-pay credit risk, patient LTV segmentation |
| `02-relational-joins-edtech` | **Online Learning Platform** | `mahasiswa`, `instruktur`, `kategori_kursus`, `kursus`, `pendaftaran`, `review` | Course catalog health, dormant user detection, instructor scorecards, fan-out-safe category rollups |
| `03-ctes-hierarchical-marketplace` | **NusaBeli E-Commerce** | `penjual`, `kategori`, `produk`, `pelanggan`, `pesanan`, `detail_pesanan`, `review` | Recursive referral & category trees, leaf-category top SKUs, inventory velocity, cohort retention, executive KPIs |
| `04-window-functions-saas` | **SaaSKu Subscription** | `pengguna`, `langganan`, `pembayaran`, `aktivitas`, `tiket_support` | MoM revenue growth, 3-month moving averages, payment-gap churn signals, user lifecycle span, top-N rankings |
| `05-date-time` | **TravelKita Hospitality** | `pelanggan`, `hotel`, `penerbangan`, `pemesanan`, `pembayaran` | Monthly booking & stay summaries, booking lead time analysis |
| `06-string-functions` | **TalentHub HR & Recruiting** | `departemen`, `karyawan`, `lamaran`, `wawancara` | Master data standardization pipelines, skill & email domain parsing |
| `07-set-operations` | **RagamMart Multi-Branch Retail** | `cabang`, `produk`, `penjualan_jakarta`, `penjualan_bandung`, `penjualan_surabaya`, `rekap_pusat` | Two-way transaction reconciliation audits, cross-branch assortment expansion |
| `08-query-best-practice` | **KopiNusa Cafe Chain** | `cabang`, `menu`, `pelanggan`, `voucher`, `pesanan`, `detail_pesanan`, `pembayaran`, `ulasan`, `target_cabang` | Legacy query refactoring (silent bug fixes), layered CTE pipelines, target achievement |

---

## Core SQL Engineering Patterns Demonstrated

1. **Fan-Out Prevention at Grain Boundaries:** Pre-aggregating independent one-to-many child tables (`pendaftaran` vs. `review`, `detail_pesanan` vs. `review`, or `pembayaran` vs. `ulasan`) inside dedicated CTEs before joining to parent dimensions so revenue and count metrics never inflate.
2. **Defensive Arithmetic & Null Semantics:** Using `NULLIF(denominator, 0)` to prevent zero-division errors, `AVG(NULLIF(biaya, 0))` to exclude subsidized/free visits from paid-ticket averages, and deliberate `COALESCE(..., 0)` vs. raw `NULL` handling for unreviewed entities.
3. **Hierarchical Data Traversal (`WITH RECURSIVE`):** Navigating multi-level seller referral networks and nested product category trees from root to leaf nodes.
4. **Time-Series & Partitioned Window Analytics:** Combining `LAG()`, `FIRST_VALUE()`, `LAST_VALUE()`, `ROW_NUMBER()`, `RANK()`, and bounded frames (`ROWS BETWEEN 2 PRECEDING AND CURRENT ROW`) for trend smoothing, deduplication, and cohort/segment benchmarking.
5. **Data Quality, Reconciliation & Layered Refactoring:** Building regex-based text cleaning pipelines, two-way `EXCEPT` reconciliation audits, leap-year-safe date bounds, and **Staging–Intermediate–Final** CTE architectures to eliminate silent bugs in legacy reporting.

---

## Curated Case Study Index

### 01. Conditional Logic & Healthcare Operations (`01-conditional-logic-healthcare`)
| File | Business Question | Key SQL Techniques |
| :--- | :--- | :--- |
| [`01_doctor_workload_severity_mix.sql`](01-conditional-logic-healthcare/01_doctor_workload_severity_mix.sql) | Evaluate doctor utilization, inpatient/ER case mix, and workload tiers including zero-visit doctors. | `LEFT JOIN`, Conditional `COUNT`, `NULLIF`, `COALESCE`, Multi-tier `CASE` |
| [`02_er_followup_priority_queue.sql`](01-conditional-logic-healthcare/02_er_followup_priority_queue.sql) | Prioritize ER follow-up calls for critical elderly/pediatric patients and flag uninsured self-pay patients. | Compound Boolean Logic (`AND`/`OR`), `COALESCE`, Custom `CASE` Ordering |
| [`03_monthly_revenue_pivot_by_visit_type.sql`](01-conditional-logic-healthcare/03_monthly_revenue_pivot_by_visit_type.sql) | Build a Jan–Apr 2025 monthly revenue matrix by visit type and classify Feb-to-Mar momentum. | Manual Pivoting (`SUM(CASE WHEN ...)`), Pattern Matching (`LIKE`), Directional `CASE` |
| [`04_cost_tier_uninsured_risk_analysis.sql`](01-conditional-logic-healthcare/04_cost_tier_uninsured_risk_analysis.sql) | Quantify revenue concentration and uninsured self-pay default exposure across billing tiers. | Value Bucketing, `GROUP BY 1`, Conditional Aggregation, `NULLIF` |
| [`05_patient_ltv_program_segmentation.sql`](01-conditional-logic-healthcare/05_patient_ltv_program_segmentation.sql) | Segment patients by insurance type, visit frequency, and spend to assign targeted care programs. | Rule-Priority `CASE` on Mixed Attributes & Aggregates |
| [`06_age_group_executive_summary.sql`](01-conditional-logic-healthcare/06_age_group_executive_summary.sql) | Summarize visits, paid average ticket, severity rate, and self-pay share across demographic brackets. | Demographic Bucketing, `AVG(NULLIF(biaya, 0))`, Threshold Recommendations |

### 02. Relational Joins & EdTech Analytics (`02-relational-joins-edtech`)
| File | Business Question | Key SQL Techniques |
| :--- | :--- | :--- |
| [`01_low_enrollment_courses_audit.sql`](02-relational-joins-edtech/01_low_enrollment_courses_audit.sql) | Identify courses with fewer than 2 enrollments (including zero-enrollment courses) for catalog revamp. | Multi-table `LEFT JOIN`, `GROUP BY`, `HAVING COUNT(...) < 2` |
| [`02_inactive_students_retention_list.sql`](02-relational-joins-edtech/02_inactive_students_retention_list.sql) | Extract registered students with zero course enrollments ranked by days since registration. | Anti-Join (`LEFT JOIN ... IS NULL`), `CAST AS DATE`, `DATEDIFF` |
| [`03_instructor_performance_scorecard.sql`](02-relational-joins-edtech/03_instructor_performance_scorecard.sql) | Build an instructor scorecard tracking active courses, valid enrollments, and average ratings. | Pre-aggregated CTEs (Anti-Fan-Out), `LEFT JOIN`, `COALESCE` |
| [`04_above_average_instructors_benchmark.sql`](02-relational-joins-edtech/04_above_average_instructors_benchmark.sql) | Benchmark each instructor's average course rating against the platform-wide rating average. | Derived Benchmark Table, `CROSS JOIN`, `HAVING` Comparison |
| [`05_executive_category_summary_dashboard.sql`](02-relational-joins-edtech/05_executive_category_summary_dashboard.sql) | Deliver a board-level category summary preserving empty categories without enrollment/review fan-out. | Multi-CTE Pipeline, `COUNT(DISTINCT ...)`, `LEFT JOIN` |

### 03. CTEs & Hierarchical Marketplace Analytics (`03-ctes-hierarchical-marketplace`)
| File | Business Question | Key SQL Techniques |
| :--- | :--- | :--- |
| [`01_seller_referral_hierarchy_recursive.sql`](03-ctes-hierarchical-marketplace/01_seller_referral_hierarchy_recursive.sql) | Map full multi-tier seller referral chains and depth levels starting from root referrers. | `WITH RECURSIVE`, `CAST(NULL AS TEXT)`, Self-Referencing Hierarchy |
| [`02_root_category_revenue_recursive.sql`](03-ctes-hierarchical-marketplace/02_root_category_revenue_recursive.sql) | Roll up completed order revenue across all nested subcategories into top-level root categories. | `WITH RECURSIVE` Tree Traversal, Multi-Table Fact Joins |
| [`03_top_selling_product_per_leaf_category.sql`](03-ctes-hierarchical-marketplace/03_top_selling_product_per_leaf_category.sql) | Identify the #1 best-selling SKU in every leaf category with price-based tie-breaking. | `NOT EXISTS` Leaf Filter, CTE, Correlated Subquery (`LIMIT 1`) |
| [`04_overstocked_slow_moving_inventory.sql`](03-ctes-hierarchical-marketplace/04_overstocked_slow_moving_inventory.sql) | Flag active products with zero sales or unit sales below the catalog average for promo pricing. | Modular CTEs, `LEFT JOIN`, `CROSS JOIN` Global Average |
| [`05_customer_acquisition_cohort_analysis.sql`](03-ctes-hierarchical-marketplace/05_customer_acquisition_cohort_analysis.sql) | Track registration-to-purchase conversion and completed GMV grouped by signup month cohort. | `STRFTIME`, Cohort Grouping, Conditional `SUM` |
| [`06_seller_quarterly_scorecard.sql`](03-ctes-hierarchical-marketplace/06_seller_quarterly_scorecard.sql) | Evaluate all sellers on active SKUs, completed GMV, unique buyers, and product review ratings. | 3-CTE Grain Isolation, `COUNT(DISTINCT ...)`, `LEFT JOIN` |
| [`07_ceo_marketplace_executive_snapshot.sql`](03-ctes-hierarchical-marketplace/07_ceo_marketplace_executive_snapshot.sql) | Consolidate 8 core marketplace health KPIs into a single-row executive overview. | 4 Single-Row Summary CTEs, `CROSS JOIN`, Anti-Join Counts |

### 04. Window Functions & SaaS Growth Analytics (`04-window-functions-saas`)
| File | Business Question | Key SQL Techniques |
| :--- | :--- | :--- |
| [`01_mom_revenue_growth_and_moving_avg.sql`](04-window-functions-saas/01_mom_revenue_growth_and_moving_avg.sql) | Track monthly SaaS revenue, MoM percentage growth, and 3-month rolling moving average. | `LAG()`, Window Frame (`ROWS BETWEEN 2 PRECEDING AND CURRENT ROW`) |
| [`02_payment_gap_churn_risk_detection.sql`](04-window-functions-saas/02_payment_gap_churn_risk_detection.sql) | Detect billing delays and inter-payment gaps (>60 days) per user as early churn signals. | `LAG() OVER (PARTITION BY ...)`, `DATEDIFF`, Multi-CTE Pipeline |
| [`03_user_activity_lifecycle_span.sql`](04-window-functions-saas/03_user_activity_lifecycle_span.sql) | Measure each user's active engagement lifespan (in days) between first and last recorded events. | `FIRST_VALUE()`, `LAST_VALUE()` (`UNBOUNDED FOLLOWING`), `DATEDIFF` |
| [`04_monthly_top_active_users_ranking.sql`](04-window-functions-saas/04_monthly_top_active_users_ranking.sql) | Rank and extract the top 3 most active users every month for customer advocacy rewards. | `ROW_NUMBER() OVER (PARTITION BY ... ORDER BY ...)`, Tie-Breaking |
| [`05_executive_revenue_dashboard_ytd.sql`](04-window-functions-saas/05_executive_revenue_dashboard_ytd.sql) | Build a 5-metric monthly executive dashboard including YTD cumulative revenue and all-time peak tracking. | Running `SUM()`, `LAG()`, Running `MAX() OVER (ORDER BY ...)` |
| [`06_subscription_plan_revenue_share.sql`](04-window-functions-saas/06_subscription_plan_revenue_share.sql) | Rank subscription tiers (`free`, `starter`, `pro`, `enterprise`) by revenue and grand-total share. | `RANK() OVER (...)`, Grand Total Window `SUM() OVER ()` |
| [`07_top_customer_per_city_contribution.sql`](04-window-functions-saas/07_top_customer_per_city_contribution.sql) | Identify the #1 highest-spending customer in each city and their share of local city revenue. | `ROW_NUMBER()` & `SUM() OVER (PARTITION BY kota)` |

### 05. Date & Time Analytics (`05-date-time`)
| File | Business Question | Key SQL Techniques |
| :--- | :--- | :--- |
| [`01_monthly_executive_summary.sql`](05-date-time/01_monthly_executive_summary.sql) | Track monthly hotel bookings, total revenue, and average length of stay excluding cancellations. | `STRFTIME`, `DATEDIFF`, Aggregation |
| [`02_monthly_booking_lead_time.sql`](05-date-time/02_monthly_booking_lead_time.sql) | Measure average days between booking timestamp and check-in date by booking month. | `DATE_TRUNC`, `CAST AS DATE`, `DATEDIFF` |

### 06. String Functions & Data Standardization (`06-string-functions`)
| File | Business Question | Key SQL Techniques |
| :--- | :--- | :--- |
| [`01_employee_master_data_cleaning.sql`](06-string-functions/01_employee_master_data_cleaning.sql) | Standardize messy employee names, `+62` international phone numbers, and corporate email addresses in one pipeline. | CTE, `REGEXP_REPLACE`, `TRIM`, `UPPER`, `LOWER`, `SPLIT_PART` |
| [`02_applicant_skill_parsing_report.sql`](06-string-functions/02_applicant_skill_parsing_report.sql) | Extract clean applicant names, primary skill, email provider domain, and total comma-separated skills. | `TRIM`, `SPLIT_PART`, `STRING_SPLIT`, `LEN`, NULL Guards |

### 07. Set Operations & Reconciliation (`07-set-operations`)
| File | Business Question | Key SQL Techniques |
| :--- | :--- | :--- |
| [`01_february_reconciliation_audit.sql`](07-set-operations/01_february_reconciliation_audit.sql) | Perform a two-way reconciliation between 3 branch transaction tables and HQ records for Feb 2024. | CTE, `UNION ALL`, Two-Way `EXCEPT`, Leap-Year-Safe Bounds |
| [`02_product_expansion_recommendation.sql`](07-set-operations/02_product_expansion_recommendation.sql) | Identify products sold in both Jakarta and Bandung but missing in Surabaya, ranked by revenue potential. | Multi-CTE, `INTERSECT`, `EXCEPT`, `UNION ALL` |

### 08. Query Best Practice & Refactoring (`08-query-best-practice`)
| File | Business Question | Key SQL Techniques |
| :--- | :--- | :--- |
| [`01_weekly_branch_report_refactored.sql`](08-query-best-practice/01_weekly_branch_report_refactored.sql) | Refactor a legacy weekly branch report to fix 4 silent bugs (LEFT JOIN filter loss, `COUNT(*)`, fan-out, un-deduped reviews). | Layered CTEs (Staging–Intermediate–Final), `ROW_NUMBER()` Dedup, Anti-Fan-Out |
| [`02_week1_target_achievement.sql`](08-query-best-practice/02_week1_target_achievement.sql) | Measure Week 1 gross revenue against branch targets with safe percentage calculation. | Reusable Grain CTE, `COALESCE`, `NULLIF` Safe Division |

---

## SQL Dialect Compatibility
Queries are written in standard analytical SQL compatible with **DuckDB** and **PostgreSQL** (`STRFTIME`, `DATEDIFF`, `::DATE` casting, `NULLIF`, `COALESCE`, `WITH RECURSIVE`, `STRING_SPLIT`, `LEN`, and ANSI SQL:2003 window functions).