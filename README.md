# PesaPap Growth Analytics

SQL, KPIs, customer segmentation and an A/B experiment for PesaPap, a Kenyan digital-payments start-up. The goal is to give the Head of Growth a KPI scorecard, answers to specific business questions in SQL, and a recommendation on whether to roll out a simplified sign-up screen.

## Project summary

- Loaded three generated CSVs (users, transactions, experiment) into a SQLite database, `pesapap.db`.
- Validated the data and found that **3,737 of 12,000 transactions (31.1%)** are dated before the user's signup date. These are excluded from all analysis through a view, `transactions_clean` (8,263 valid transactions).
- Answered eight business questions (a to h) in SQL, including a running total, `RANK()`, `HAVING`, a CTE with `CASE WHEN`, and `LAG`.
- Built a KPI scorecard with a metric dictionary, RFM customer segments and a monthly cohort retention table (incomplete cells flagged).
- Analysed the onboarding experiment with a chi-square test and a 95% confidence interval, and estimated the business impact of a rollout.

## Headline recommendation

**Roll out the simplified sign-up screen.** Group B converted at 13.81% against 10.46% for group A (+3.34 percentage points, a 32.0% relative lift, chi-square p = 0.0052, 95% CI 1.01 to 5.67 points). Under stated assumptions the central estimate is about 25 extra conversions a month. Roll out in stages and monitor, because the impact figures depend on assumptions (see `reports/growth_memo.md`).

## Repository contents

| Path | Purpose |
|---|---|
| `generate_data.py` | Dataset generator (seed 77), unchanged from the brief |
| `sql/queries.sql` | Validation query, the clean view, and questions (a) to (h), each with its business question as a comment |
| `pesapap_analysis.ipynb` | Builds `pesapap.db`, runs every query with `pd.read_sql`, KPI scorecard, RFM, cohorts, experiment |
| `reports/growth_memo.md` | One-page memo: Result, Impact, Recommendation, Caveats |
| `requirements.txt` | Python libraries used |
| `.gitignore` | Excludes `*.db` and the generated CSV files |

## Database tables

### `users` (3,000 rows)
| Column | Type | Key |
|---|---|---|
| `user_id` | INTEGER | **Primary key** |
| `signup_date` | TEXT (YYYY-MM-DD) | |
| `county` | TEXT | |
| `acquisition_channel` | TEXT | |

One row per registered user.

### `transactions` (12,000 rows)
| Column | Type | Key |
|---|---|---|
| `txn_id` | INTEGER | **Primary key** |
| `user_id` | INTEGER | **Foreign key** to `users(user_id)` |
|
