# PesaPap Growth & Onboarding Experiment Memo

**To:** Head of Growth, PesaPap
**From:** Data Analytics Team
**Subject:** H1 Growth Performance & Simplified Onboarding Screen (Group B) Rollout Decision

---

## Result

The simplified onboarding screen (**Group B**) produced a statistically significant improvement in user conversion compared to the standard onboarding flow (**Group A**):

* **Control (Group A) Conversion Rate:** 10.46% (151 / 1,443 users)
* **Treatment (Group B) Conversion Rate:** 13.81% (215 / 1,557 users)
* **Absolute Lift:** +3.34 percentage points (95% CI: [1.01 pp, 5.67 pp])
* **Relative Lift:** +31.96% (95% CI: [6.18%, 57.74%])
* **Statistical Significance:** Pearson's chi-square = 7.8197 (df = 1), **p = 0.005168** (< alpha = 0.05). Randomization checks confirmed balanced group sizes (p = 0.0374, no Sample Ratio Mismatch).

Across PesaPap's overall platform (after filtering out 31.14% pre-signup timestamp anomalies), **2,716 of 3,000 registered users (90.53%)** generated **8,263 valid transactions** totaling **KES 10,956,778.00** (ATV: **KES 1,326.00**; ARPU: **KES 4,034.16**). Within active users, the **Champions** RFM segment accounts for **40.68%** of total transaction value.

---

## Impact

* **Incremental Conversions:** Rolling out the simplified onboarding screen across a 3,000-user acquisition cohort yields approximately **100 incremental converted users** (+3.34 percentage points).
* **Revenue Upside:** At PesaPap's validated ARPU of **KES 4,034.16**, this lift translates to approximately **KES 404,742.71** in incremental gross transaction volume per 3,000 users—with a conservative lower-bound estimate (using the bottom of the 95% confidence interval, +1.01 pp) of **KES 122,708.92**.

---

## Recommendation

**Launch the simplified onboarding screen (Group B) to 100% of new users**, paired with two post-launch guardrails:

1. **Monitor Downstream Activation & Retention:** Track 30-day transaction activation and Month-1 cohort retention for newly onboarded users over the first four weeks post-rollout to confirm that higher top-of-funnel signup conversion translates into sustained payment volume rather than low-intent signups.
2. **Pair Onboarding with RFM Lifecycle Nudges:** Target *New / Recent Users* and *Potential Loyalists* with early product prompts to move them into the high-value *Champions* segment.

---

## Caveats

1. **Pre-Signup Timestamp Anomalies (31.14% of Raw Transactions):** Data validation identified 3,737 out of 12,000 raw transactions with `txn_date < signup_date` (likely backfilled test records or clock-sync drift). These records were excluded from all revenue, KPI, RFM, and cohort calculations; engineering should audit ingestion logging before live rollout monitoring.
2. **Top-of-Funnel Scope & Incomplete Recent Cohorts:** The `experiment` table measures initial signup conversion (`converted`) rather than long-term net revenue retention or customer support friction. Additionally, recent signup cohorts in the retention matrix have incomplete observation windows and were flagged/excluded from loyalty conclusions.
