# PesaPap Growth Analytics

## Project summary

This project analyses synthetic Kenyan digital-payments data for PesaPap. It includes a reproducible data generator, SQL answers to eight business questions, a Python/Jupyter analysis, customer activity segmentation, cohort retention, an onboarding A/B test, and a short growth memo.

**Headline:** Group B converted at 13.81% (215/1,557), compared with 10.46% (151/1,443) for group A. The absolute difference is 3.34 percentage points (31.96% relative lift); Pearson chi-square p = 0.0052 and the approximate 95% confidence interval is 1.01–5.67 percentage points. Recommend a limited monitored rollout with a persistent holdout, after reviewing the statistically imbalanced group allocation (50/50 goodness-of-fit p = 0.0374).

## Repository contents

- `generate_data.py` — creates the three reproducible CSV datasets.
- `sql/queries.sql` — validation plus questions a–h.
- `pesapap_analysis.ipynb` — Python analysis, SQL execution, RFM, cohort and experiment evaluation.
- `reports/growth_memo.md` — decision memo for the Head of Growth.
- `requirements.txt` — Python dependencies.
- `.gitignore` — excludes generated data, databases and temporary files.

## Data model

| Table | Grain | Primary key | Relationship |
|---|---|---|---|
| users | One registered user | user_id | Parent of transactions; one-to-one with experiment |
| transactions | One payment transaction | txn_id | user_id references users.user_id |
| experiment | One assigned user | user_id | user_id references users.user_id |

The generator creates 3,000 users, 12,000 transactions and 3,000 experiment assignments. The random seed is fixed at 77.

## Run the project

Use Python 3.10 or later.

```bash
pip install -r requirements.txt
python generate_data.py
jupyter notebook pesapap_analysis.ipynb
```

Run the notebook from the project root. It loads the generated CSVs into SQLite and executes the SQL analysis. The CSV files and database are generated locally and intentionally excluded from Git; run the generator after cloning.

## Key findings

- 2,943 users (98.10%) made at least one recorded transaction.
- Gross transaction value: KES 15,979,309; average transaction value: KES 1,331.61.
- Group B's observed conversion was 3.34 percentage points higher than group A.
- 356 users (11.87%) signed up before transaction observation began. They are retained, but early lifecycle activity is left-truncated.
- June transaction observations end on 13 June 2026, so June month-on-month comparisons are partial-month comparisons.

## Interpretation and limitations

All records are synthetic and do not describe actual PesaPap customers or performance. Gross transaction value is payment value, not revenue or profit. Conversion is not necessarily a successful first payment. The experiment allocation imbalance should be investigated before scaling; retain a randomized holdout and monitor successful payments, repeat use and transaction value. The confidence interval uses a normal approximation.
