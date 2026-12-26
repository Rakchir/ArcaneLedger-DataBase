# How Arcane Ledger scores gear

**Methods paper · 0.16.0 beta · WoW Forever · 26 December 2026 · Draft for public review**

[Addon source](https://github.com/Rakchir/ArcaneLedger) · [Download the coefficient table](weights.csv) · [Original research note and references](audit-01.md)

## What the numbers mean

A score estimates an item's value for a selected role. A point is a unit of preference within a profile. It is neither a percentage nor a prediction of damage or healing per second. Comparing scores across specializations is misleading because their units differ.

This edition covers nine classes, 28 profiles and 243 explicit base coefficients. The [preset file](Profiles.lua) matches the archived 0.6.0 beta file byte for byte. The [original audit](audit-01.md) found only 16 distinct sets of coefficients. Shared coefficients limit how specifically the defaults represent different roles.

## Where the data comes from

| Input | Source | What can be checked |
|---|---|---|
| Base weights | [Profiles.lua](Profiles.lua) and [weights.csv](weights.csv) | Every shipped coefficient. Missing stats receive zero. |
| Item attributes | Game item data and parsed tooltip lines, [parser](Stats.lua) | Which stat labels are recognized and how the score is rounded. |
| Optional level and raid adjustments | [Weights.lua](Weights.lua) | Level bands, specific reference stats and raid factors. |
| Talent adjustments | [Detection.lua](Detection.lua) and [calibration rules](Calibration.txt) | Supported ranks, dependencies and exclusions. |
| External comparison | [Historical audit, table and bibliography](audit-01.md) | The December 13 simulation snapshot and ratio comparisons used to question defaults. |

**Evidence limit.** The available project records do not establish an empirical derivation for every original coefficient. Treat these numbers as provisional design estimates. The external simulations were used for comparison. They cannot retroactively establish the source of a preset. The historical sources and simulation results have not been independently replicated for this release.

## Calculation

For each recognized attribute, multiply the amount by its effective weight. Sum the products and round the total to two decimal places. The implementation uses floor(total × 100 + 0.5) / 100. A recognized stat with zero weight contributes nothing. A missing item record or an item without supported stats cannot establish that an item has zero value.

For an Arcane Mage using base weights, 10 Intellect contributes 10 × 0.8 = 8 points. Four Spell Power contributes 4 × 1 = 4. The score is **12.00**.

### How a different weight can reverse a recommendation

Compare a chest with 7 Intellect and 3 Spell Power to one with 11 Spell Power. The remaining stats are identical. If Spell Power is worth 1, the first chest wins when 7 × weight + 3 exceeds 11. The threshold is 8/7, roughly 1.143.

| Intellect weight | First chest | Second chest | Difference |
|---:|---:|---:|---:|
| 0.80 base | 8.60 | 11.00 | −2.40 |
| 1.13 raid example | 10.91 | 11.00 | −0.09 |
| 1.20 alternate build in the historical study | 11.40 | 11.00 | +0.40 |

The alternate build illustrates sensitivity. It is not a shipped default. The original study reports uncertainty of about 0.07 points for the seven Intellect in the second row before accounting for build or encounter mismatch.

### How external ratios are calculated

Measure the output change from a small increase in a stat and divide by the number of points added. Repeat for a reference stat. Divide the first marginal change by the second, provided the reference change is nonzero. Compare that ratio to the two addon weights divided in the same order. Reference stats and scenario assumptions matter. A healing benchmark with constant demand cannot establish a general leveling weight.

The [historical comparison](audit-01.md) flagged 17 of 25 comparable profiles using a 25% relative difference threshold. Three survival profiles lacked a matching benchmark. This is a screening result, not an item-ranking error rate. Refer to the dated note for hotfix caveats and external links.

### Which weights actually apply

General character edits override defaults. Enabled level bands inherit those edits and take precedence at levels 1–19, 20–39 and 40–59. At 60 a supported optional raid adjustment uses its reference coefficient and skips experimental talent calibration. Explicit target edits, including zero, take priority.

For a Holy Priest with Spiritual Guidance at rank 5, the experimental adjustment adds 5 × 0.05 × Healing Power weight to the base Spirit weight. With Healing Power set to 2 and Spirit unedited, the result is 0.65 + 0.50 = **1.15**. An explicit Spirit weight of zero remains zero. Use the in-game command `/alc calibration` to inspect the active calculation.

## Equipment and price

A weapon's own Score remains separate from its effect on both hands. Upgrade is the best supported resulting pair score minus the current pair score. Only the candidate and equipped items are considered. A staff scoring 48 replaces a main hand scoring 30 and a shield scoring 12. The gain is 48 − (30 + 12) = **6**. At 3 gold, Up/Gold is **2**. A one-handed weapon worth 35 replacing the staff alone yields **−13**. An off-hand alone cannot replace the staff in this model.

These comparisons do not model every proficiency, unique-equipped category, proc, set bonus or off-hand damage penalty. Verify uncertain combinations in game. Grouped auction prices may differ from an exact listing.

## Reproduction and review

Run `texlua export.lua Profiles.lua > regenerated.csv` and compare the output with [weights.csv](weights.csv). Review this edition against the corresponding addon version. To propose a correction include the profile, level, relevant talents, stat units, source date, formula, example items and expected result. Omit account and character identifiers.
