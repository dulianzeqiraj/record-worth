# Plan of the field test

Fixed on 26 December 2026, before the programs were run on the test wells.

## 1. Question

An ensemble update learns from N members how a record is related to a goal. The
variance that the update leaves is then taken as the worth of the record. The
test asks whether this worth is real when the members are wells and not model
runs, and whether the left-out check shows the real worth.

## 2. Data

GEMS-GER, version 5 (https://doi.org/10.5281/zenodo.24277110): weekly groundwater
levels of 3207 wells in Germany, 1991 to 2022. Weeks that were filled by the
authors of the data set are marked in the files and are not used as observations.

## 3. Pilot and test wells

400 wells were drawn at random (notes/pilot_wells.txt). They were used to choose
the rules below. The other 2807 wells are the test wells. They were not looked at
for this question before the plan was fixed. All results are for test wells.

## 4. First test: the record of a new well

* Case: one well in one year from 2001 to 2022.
* Record: the weekly levels of the last 1, 4, 13, 26 or 52 weeks before 1 April.
* Goal: the mean level of September, October and November of the same year.
* Both are in standard units: the mean and the standard deviation of the well come
  from its observed weeks before the 52 weeks begin.
* A case is used when all 52 weeks before 1 April, at least 10 of the 13 autumn
  weeks and at least 260 earlier weeks were observed.
* A useless record for comparison: the 52 weeks of another well drawn at random.
* Error of the instrument: standard deviation 0.05 (also 0.02 and 0.10).
* Draws: each well enters with one year drawn at random. N wells are the members,
  all other wells are the cases on which the update is tried. N is 50, 100, 200,
  400, 800 or 1600.
* The same test is made within each single year with N = 100.

## 5. Second test: a stand-in for a well

* Goal: the autumn level of a well. Record: the autumn level of another well in the
  same year. Members: N years out of the 32 years 1991 to 2022, N = 10, 15 or 20.
* The stand-in is the well with the highest correlation among the 1, 3, 10, 30,
  100 or 300 nearest wells, or among all wells.
* A well is used when at least 10 of the 13 autumn weeks were observed in all years.
* The years are drawn at random (20 draws). As a second case the first N years are
  the members and all later years are used for the trial.

## 6. Measures

Worth is the share of the mean square error of the goal that disappears when the
record is used. Four values are compared: the worth claimed by the members, the
real worth on the other cases, the worth from the closed correction and the
left-out worth. In the second test the left-out worth is computed twice, with the
choice of the well repeated for every year left out and with the choice kept.

## 7. What is expected

1. With 100 members the 52-week record claims a worth of at least 0.60, and its
   real worth is at most 0.30.
2. With 50 and with 100 members the claimed worth grows with the length of the
   record, but the real worth of 52 weeks is lower than that of the last week.
3. The left-out worth differs from the real worth by no more than 0.05 for 100 or
   more members and by no more than 0.10 for 50 members, for every length.
4. With 100 members the record of another well claims a worth of at least 0.30
   although its real worth is below zero.
5. When the factor on the noise is chosen by the left-out check (100 members, 52
   weeks), the real worth is higher than that of the last week alone and at least
   0.20 higher than without the factor.
6. In each of the 22 single years the claimed worth of the 52-week record is
   higher than its real worth.
7. Second test, 10 years, choice among all wells: the claimed worth is at least
   0.75 and the real worth at most 0.50. The left-out worth with the choice kept is
   at least 0.15 too high.
8. Second test, years drawn at random: the left-out worth with the choice repeated
   is never more than 0.05 above the real worth.

Two weak points were seen in the pilot and are expected again. The closed
correction is too favourable for long records, because the wells differ in the
size of their swings. In the second test with the first N years the left-out worth
is higher than the real worth in the later years, because the later years are not
like the first ones.

## 8. Rules for the report

Every expectation is reported, whether it is met or not. The rules, the programs
and the list of wells are not changed after the first run on the test wells. Any
further analysis is named as such. The file field_test_plan.sha256 holds the
checksums of this plan, of the list of pilot wells and of the programs.
