# PesaPap Growth Memo

**To:** Head of Growth  
**Subject:** Growth scorecard and simplified onboarding experiment  
**Data window:** 15 January–13 June 2026 (synthetic data)

## Result

PesaPap's synthetic dataset contains 3,000 registered users and 12,000 transactions. A total of 2,943 users transacted at least once (98.10%). Gross transaction value was **KES 15,979,309**, with an average transaction value of **KES 1,331.61** and 4.08 transactions per transacting user.

The onboarding experiment recorded 151 conversions from 1,443 users in group A (**10.46%**) and 215 from 1,557 users in group B (**13.81%**). Group B improved conversion by **3.34 percentage points**, equivalent to a **31.96% relative lift**. The two-sided Pearson chi-square test returned **p = 0.0052**; the 95% confidence interval for the absolute lift (B − A) is **1.01 to 5.67 percentage points**. This is statistically significant at the 5% level.

## Impact

If the observed difference were reproduced at scale, the simplified onboarding flow could generate roughly **34 additional conversions per 1,000 eligible users** compared with the current flow. Send Money contributes the largest transaction share (34.67%), while Mombasa has the highest gross transaction value in this sample (KES 3.46 million). These are descriptive results, not causal channel or county effects.

## Recommendation

Move group B into a **limited, monitored rollout** while retaining a randomized holdout. Before expanding, verify the experiment assignment process and confirm that the conversion lift persists for successful first payments, repeat transactions and gross transaction value. If those downstream measures remain healthy, increase rollout exposure gradually.

## Caveats

- The data is synthetic; findings are for the exercise and are not evidence about real PesaPap performance.
- The 50/50 group allocation check is statistically imbalanced (A: 1,443; B: 1,557; goodness-of-fit p = 0.0374). Assignment logs and eligibility rules should be checked before scaling.
- June 2026 contains data only through 13 June, so June month-on-month declines are not full-month comparisons.
- The signup table begins on 1 January, but transaction capture begins on 15 January. **356 users (11.87%)** signed up before transaction observation began; their early lifecycle activity is not fully observed.
- Gross transaction value is not revenue or profit. Conversion is not defined as a completed payment in the supplied data.
- The 95% interval uses a normal approximation. The experiment file has no exposure timestamps, device/segment fields or randomization audit trail.
