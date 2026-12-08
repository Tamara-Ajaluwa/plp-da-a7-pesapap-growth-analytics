# PesaPap Fintech Growth Analytics (`plp-da-a7-pesapap-growth-analytics`)

## Project Summary
End-to-end growth analytics, SQL reporting, customer segmentation (RFM & Cohort Retention), and A/B experiment evaluation for **PesaPap**, a Kenyan digital-payments start-up.

### Headline Recommendation
**Roll out the simplified onboarding screen (Group B) to 100% of users.** Group B increased onboarding conversion from **10.46%** to **13.81%** (**+3.34 pp** absolute lift / **+31.96%** relative lift, chi-square = 7.8197, p = 0.005168), representing an estimated **KES 404,742.71** in incremental gross transaction volume per 3,000 users (conservative lower bound: **KES 122,708.92**).

---

## Database Schema & Keys (`pesapap.db`)

1. **`users`**
   * **Primary Key:** `user_id` (INTEGER)
   * **Columns:** `user_id`, `signup_date` (TEXT, `YYYY-MM-DD`), `county` (TEXT), `acquisition_channel` (TEXT)
2. **`transactions`**
   * **Primary Key:** `txn_id` (INTEGER)
   * **Foreign Key:** `user_id` -> `users.user_id`
   * **Columns:** `txn_id`, `user_id`, `txn_date` (TEXT, `YYYY-MM-DD`), `product` (TEXT), `amount` (REAL, in KES)
3. **`experiment`**
   * **Primary Key / Foreign Key:** `user_id` -> `users.user_id`
   * **Columns:** `user_id`, `group` (TEXT: `'A'` Control vs. `'B'` Simplified Onboarding), `converted` (INTEGER: `0` or `1`)

---

## Repository Structure

    plp-da-a7-pesapap-growth-analytics/
    ├── README.md
    ├── generate_data.py
    ├── pesapap_analysis.ipynb
    ├── requirements.txt
    ├── .gitignore
    ├── sql/
    │   └── queries.sql
    └── reports/
        └── growth_memo.md

---

## How to Run

1. **Install dependencies:**

    pip install -r requirements.txt

2. **Generate the synthetic dataset (seed 77):**

    python generate_data.py

   This creates `users.csv`, `transactions.csv`, and `experiment.csv` locally (excluded from Git via `.gitignore`).

3. **Run the analysis notebook:**
   Open and execute `pesapap_analysis.ipynb` top-to-bottom to build `pesapap.db`, run data validation and SQL queries (`a–h`), generate the KPI scorecard, plot the RFM/cohort retention heatmap, and verify the A/B test results.
