# When does an item upgrade change sides?
## A stat-weight audit for Arcane Ledger

Research note 01 · Draft for public review · 17 December 2026  
Add-on 0.6.0 beta · WoW Forever · No changes to live scoring

### Finding

The add-on exposes 28 profiles across nine classes but uses only 16 distinct sets of weights. All five healing presets share a single set. A comparison with published level-60 simulations found a gap of at least 25% in one selected stat ratio for 17 of 25 comparable profiles. The other three profiles prioritize tank survival, which the selected benchmark does not measure. This is a screen for profiles to investigate. A gap does not establish an error rate or identify the better item for every player.

### One decision that changes

Consider two chests with identical remaining stats. One has 7 Intellect and 3 spell power. The other has 11 spell power. The first wins if one Intellect is worth more than 8/7, or 1.143 spell power.

| Assumption | First chest | Second chest | Difference |
|---|---:|---:|---:|
| Ledger Arcane default, 0.80 | 8.60 | 11.00 | −2.40 |
| Level-60 Arcane example, 1.13 | 10.91 | 11.00 | −0.09 |
| Level-60 Arcane Fire example, 1.20 | 11.40 | 11.00 | +0.40 |

The two raid examples use different builds [1]. In the Arcane example the published standard error of 0.01 per Intellect becomes 0.07 for seven points. The 0.09 gap is too small to present as a confident upgrade. The reported errors also exclude model and gear mismatch. In an interface, show a close call when plausible profiles disagree.

### What we can say while leveling

**Arcane Mage, level 20.** The Arcane Blast buff contributes 0.12 spell damage per Intellect per active stack [4]. Seven Intellect adds 0, 0.84, 1.68, 2.52 or 3.36 spell damage at zero through four stacks. With 3 spell power, that chest therefore contributes at most 6.36 direct bonus points from these two effects. The other chest contributes 11. The 7 Intellect also provides 105 maximum mana above the initial attribute threshold [5] plus spell crit. Bonus spell damage is scaled by each spell. Mana only improves output when it changes casts or recovery time. Do not add the stack bonus again to a simulation weight that already models it.

For the player's Hook Dagger, 14 spell power and 3 Intellect score 16.40 under Ledger's current preset. That is a useful software regression check. It does not validate the preset.

**Holy Priest, level 40.** Compare 5 Spirit with 11 healing plus 4 damage-only. With full Spiritual Guidance, 5 Spirit adds up to 1.25 healing power before any other Spirit modifiers [6]. The healing piece has a 9.75 healing-power advantage in that comparison. With no such talent the gap is 11. These are stat points, not health per cast. Spirit also restores mana. A sustained encounter in which that mana prevents a missed heal is a different objective from burst healing. Keep damage-only bonuses out of the healing total. Verify the talent on the live client before using this conditional calculation.

No validated level-20 Mage or level-40 Priest dungeon coefficient set was established in this review. Leveling guides support playstyle choices [7] but do not measure marginal values for these characters.

### Evidence and method

The baseline is the unmodified Profiles.lua in Arcane Ledger 0.6.0. A duplicate means every named weight and value matched after sorting. The external comparison uses Swing Timer's December 13 results [1, 2]. I calculated the comparisons from their published results. I did not run their engines or collect player logs.

The archived metadata identifies phase 1, level-60 raid gear and buffs, consumables, one level-63 target, 120 seconds, item database 1.60.1.71346 with hotfix data through December 12, WoWSims Forever b493565 and Forever Sims 0.39.0. The study used 20,000 fights per perturbation in four blocks. Healing assumes continuous demand from one injured ally. Discipline and Holy use different engines. Differences can reflect both mechanics and methodology.

For each stat, estimate its marginal effect as (output after adding points − baseline output) / points added. Divide this by the equivalent change for the reference stat. Use damage per second for damage builds and effective healing per second for a specified healing scenario. The table compares this published ratio with Ledger's stat weight divided by its reference weight. Example: a weight of 1 for Strength and 0.5 for attack power means 2 AP per Strength.

**Units matter.** The external Arcane example assigns 10.8 SP to one percentage point of crit and 16.8 SP to one percentage point of spell hit at its starting gear. The editor uses rating points. Never paste those numbers directly. Divide by the client-verified rating required for one percentage point at the selected level. Apply hit only to usable rating below the relevant cap. Remove the equipped item from the baseline before comparing replacements. An unknown conversion is not a measured zero.

### Profile audit

SP means spell power, AP attack power and RAP ranged attack power. The first stat is worth the listed number of reference points. A range spans selected builds, not a statistical confidence interval. Gap is the nearest benchmark minus Ledger. The 25% screening threshold is an editorial choice calculated as absolute gap divided by Ledger. The simulation column contains historical comparisons, not proposed universal defaults.

| Class and spec | Ratio | Ledger | Raid example | Gap |
|---|---|---:|---:|---:|
| Mage · Arcane | Intellect / SP | 0.80 | 1.13 | +0.33 |
| Mage · Fire | Intellect / SP | 0.65 | 0.36 | -0.29 |
| Mage · Frost | Intellect / SP | 0.65 | 0.21–0.34 | -0.31 |
| Priest · Holy | Intellect / healing | 0.75 | 3.73 | +2.98 |
| Priest · Discipline | Intellect / healing | 0.75 | 2.21 | +1.46 |
| Priest · Shadow | Intellect / SP | 0.65 | 0.27 | -0.38 |
| Druid · Balance | Intellect / SP | 0.65 | 0.22 | -0.43 |
| Druid · Feral Cat | Agility / AP | 2.00 | 2.60 | +0.60 |
| Druid · Feral Bear | Survival | — | — | Threat only |
| Druid · Restoration | Intellect / healing | 0.75 | 5.36 | +4.61 |
| Hunter · Beast Mastery | Agility / RAP | 2.00 | 3.07 | +1.07 |
| Hunter · Marksmanship | Agility / RAP | 2.00 | 3.08 | +1.08 |
| Hunter · Survival | Agility / RAP | 2.00 | 3.24 | +1.24 |
| Paladin · Holy | Intellect / healing | 0.75 | 2.91 | +2.16 |
| Paladin · Protection | Survival | — | — | Threat only |
| Paladin · Retribution | Strength / AP | 2.00 | 2.40 | +0.40 |
| Rogue · Assassination | Agility / AP | 2.00 | 2.04 | +0.04 |
| Rogue · Combat | Agility / AP | 2.00 | 1.84–1.90 | -0.10 |
| Rogue · Subtlety | Agility / AP | 2.00 | 1.88–1.92 | -0.08 |
| Shaman · Elemental | Intellect / SP | 0.65 | 0.23 | -0.42 |
| Shaman · Enhancement | Strength / AP | 2.00 | 2.19 | +0.19 |
| Shaman · Restoration | Intellect / healing | 0.75 | 3.63 | +2.88 |
| Warlock · Affliction | Intellect / SP | 0.65 | 0.40–0.41 | -0.24 |
| Warlock · Demonology | Intellect / SP | 0.65 | 0.47–0.53 | -0.12 |
| Warlock · Destruction | Intellect / SP | 0.65 | 0.39 | -0.26 |
| Warrior · Arms | Strength / AP | 2.00 | 2.16 | +0.16 |
| Warrior · Fury | Strength / AP | 2.00 | 2.16 | +0.16 |
| Warrior · Protection | Survival | — | — | Threat only |

Build selection follows the matching spec in [1]. Arcane and Fire use their named builds, excluding hybrids. Frost includes both variants. Hunters use ranged setups, Retribution uses Unsealed Wrath and Subtlety includes both listed variants. Other ranges combine the corresponding named alternatives. This tests one ratio per comparable profile, leaving weapon DPS, school-specific bonuses, secondary stats and full gear-set interactions for separate validation.

### Release decisions

1. Keep existing presets labeled as estimates. Separate leveling, dungeon and raid profiles. Offer raid data as an opt-in benchmark only after checking units and tuning. Preserve custom overrides.
2. Prioritize healers and hit caps. In [1], Holy Priest has 3.73 healing equivalents per Intellect, 3.52 per Spirit and 8.33 per MP5. These values describe a mana-limited stress test. A low-damage group with frequent overhealing can behave very differently. Do not transfer the numbers to dungeon defaults.
3. For tanks, report survivability separately from threat. For weapons, test complete hand combinations. Compare a school-specific bonus using the spells that actually benefit from it. Flag unmodeled effects and unconfirmed zeros.
4. For a reproducible next pass, record build, level, talents, race, gear, buffs, target and rotation. Test short trash pulls, sustained bosses and repeated pulls including drinking. Repeat with different gear and mana budgets. Use paired seeds for baseline and changed builds. Check half and double perturbations for unstable weights. Validate on held-out item swaps with full simulations or controlled logs. Publish rank agreement, missed upgrades, uncertainty and sample size. When no appropriate engine exists, leave that profile provisional.

### Hotfix review protocol

The simulation snapshot predates Blizzard's December 15 healer changes and December 16 Fury correction [3, 8]. Flag Holy Paladin, Restoration Shaman, Discipline and other Priest builds using the affected spells, plus Fury. Check whether each engine already incorporated announced changes. Review affected encounter assumptions separately. Do not assume every Priest build or every item changed.

- Check the official rolling post and new Forever tuning announcements daily. Save the date, section text and source URL. Compare section contents as well as timestamps to catch silent edits. Separate announced, live and reverted changes.
- Map spells, talents, item changes, rating conversions and encounter changes to affected profiles. Mark only those profiles pending review. For a global change, retest every dependent profile.
- Confirm the simulator implements the live change. Re-run the matched old and new setups. Review large differences, rating units, cap boundaries and item-rank reversals. A 10% spell buff does not imply a 10% stat-weight increase.
- Keep the previous validated table until review passes. Version the data separately from the code. Publish a dated change log, engine identifiers, tests and known gaps. Ship approved tables in the next add-on ZIP and update the web calculator from the same reviewed source. Preserve user overrides and retain the prior version for rollback.

### Publication

Publish a readable research page at /research with dated, immutable editions, a methodology section and downloadable analysis. Keep a visible status for each profile. Link to upstream data and check redistribution rights before mirroring third-party datasets. This draft is an independent analysis with no Blizzard endorsement or peer review.

### References

1. [Swing Timer, stat-weight tables and methodology](https://swingtimer.com/wow-forever/stat-weights/) — December 13 snapshot.
2. [Swing Timer, machine-readable run metadata and results](https://swingtimer.com/data/answers/stat-weights.json) — live endpoint, may change.
3. [Blizzard, rolling Forever hotfixes](https://news.blizzard.com/en-us/article/24315281/wow-forever-hotfixes-december-16-2026) — article 24315281.
4. [Wowhead, Forever Arcane Blast](https://www.wowhead.com/forever/changes/spellbook/mage/arcane-blast).
5. [StatRat, Mage attribute conversions](https://statrat.info/classes/mage/).
6. [Wowhead, Spiritual Guidance, PTR reference](https://www.wowhead.com/forever-ptr/spell=14901/spiritual-guidance) — conditional example only.
7. [Mobalytics, Forever Mage leveling](https://mobalytics.gg/wow-forever/classes/mage-leveling-guide).
8. [Blizzard tuning preview archived by Blue Tracker](https://www.bluetracker.gg/wow/topic/us-en/2447984-wow-forever-class-tuning-incoming-december-15/).
9. [Pawn Forever, author’s description of weight sources and cap assumptions](https://github.com/turlockmike/pawn-forever) — a comparison of methods, not an independent replication.
