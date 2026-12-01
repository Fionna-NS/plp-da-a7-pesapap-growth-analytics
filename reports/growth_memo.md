# Growth memo: simplified sign-up screen

**To:** Head of Growth  **From:** Fionna Nchagwa Sibora

## Result
The simplified sign-up screen (group B) converted **13.81%** of users (215 of 1,557) against **10.46%** for the current screen (151 of 1,443). That is **+3.34 percentage points, a 32.0% relative lift**. A chi-square test gives p = 0.0052, and the 95% confidence interval for the gain is **1.01 to 5.67 points**, entirely above zero. A gap this large is very unlikely to be chance.

## Impact
Assuming about 750 sign-ups a month (the average of our four observed monthly cohorts) and KES 4,034 of transaction value per converted user (the observed average per active user), rolling out B adds roughly:

| Scenario | Extra conversions / month | Extra transaction value per monthly cohort (KES) |
|---|---|---|
| Low (CI lower bound) | 8 | 31,000 |
| Central estimate | 25 | 101,000 |
| High (CI upper bound) | 43 | 172,000 |

Over twelve monthly cohorts the central estimate is about **KES 1.2 million** in transaction value (range KES 0.4M to 2.1M). This is transaction value, not PesaPap revenue, because the data has no fee or margin information.

## Recommendation
**Roll out the simplified screen.** Even the low end of the interval is a gain, and the change is cheap to reverse. Roll it out in stages (50% of new users first, then 100%) and track conversion and 30-day activity. Roll back if B's conversion falls to A's level or below.

## Caveats
- **Assumptions drive the impact figures.** The value per converted user (KES 4,034) is the weakest one. The experiment data does not define "converted", and converters may be worth less than the average active user.
- **Group sizes are slightly unequal** (51.9% in B, balance test p = 0.039). This is probably chance and does not bias the rates, but it is worth noting.
- **Data quality.** 3,737 of 12,000 transactions (31.1%) were dated before the user's signup date. I excluded them, so all KPIs, segments and cohorts understate activity, and the issue should be raised with the data owner.
- **Partial months.** January and June are incomplete, so month-over-month growth for those months is unreliable.
- **Scope.** One experiment, with no information on how long it ran. It measures conversion only, not whether converted users stay active longer, and the effect may not stay the same at full rollout.
