# Plan of the test with French wells

Fixed on 27 December 2026, before any plan or comparison was computed with the
French levels.

## 1. Question

Several users share a monitoring network. From a few years of levels one can
compute how much worse a shared plan serves them than plans of their own (the
price of sharing). Does the price computed from the same years that gave the plan
tell whether the users have a conflict? Does the price from cross-validation?

## 2. Data

Levels of the public service Hub'Eau (hubeau.eaufrance.fr), only readings with the
mark "Correcte". The wells were chosen by wo_run_fetch_france from the list of
stations (data/france_stations.csv), by position, first and last date and number
of readings, at random where a district had more than 45. 671 wells were
downloaded; the monthly values are in cases/france/levels.csv.

What had been looked at before this plan: the dates, the marks and the number of
readings, the months without readings, and one line of the table of levels that was
printed to see its form. No plan, no correlation and no price had been computed.

The years 1996 to 2024 and the limit of one gap in ten were chosen because they
leave most wells: 486 wells with a record and all three goals, 26 districts.

## 3. Users, record and goals (cases/france)

The date of the forecast is 1 April.

* Record: the mean level of March at one well, error 0.02 m.
* Towns: highest level of the well from April to September.
* Farmers: mean level of June to August.
* Nature: lowest level of July to December.

Every well belongs to one user, whose goal is asked for at this well. The error
of a user is the mean over the wells, each as a share of its variance.

## 4. Test (wo_run_districts)

* A district is a circle of 40 km radius with at least 9 wells. Its wells, at most
  36, are dealt to the three users in turn.
* Near: the three users of one district share a plan.
* Far: the three users live in three districts at least 150 km apart, which are
  combined at random in every draw. The plan can choose wells of all three.
* 20 draws. In each of them N years drawn at random give the plans, N = 12, 16 or
  20. The other years are the new cases.
* Plans of one to three wells: one for each user alone, one with the smallest sum
  of the errors, one with the smallest error of the user served worst.
* Price: error with the shared plan minus error with the user's own plan. It is
  apparent (the N years themselves), real (the other years) or checked (one of the
  N years left out at a time, with the whole choice repeated).
* First well: the years are divided at random into two halves, 40 times. How often
  is the same first well chosen by one user in both halves, and by two users in
  the same half?

The numbers of the random streams are written in the program.

## 5. Statistics

The district is the unit. For every district the price is averaged over its users
and the draws. The median over the districts is given with a 95% interval from
2000 samples of districts, drawn with replacement.

## 6. What is expected

For one well and the smallest sum, with 16 and with 20 years:

1. Near: the apparent price is higher than the real one. The interval of the
   median difference lies above zero.
2. Near: the checked price shows no conflict. The interval of its median contains
   zero or lies below it.
3. Far: the conflict is real. The interval of the median real price lies above zero.
4. Far: the checked price shows it. The interval of its median lies above zero.
5. One user with other years chooses the same first well less often than two users
   with the same years. The interval of the median difference lies above zero.

A statement counts as found only if it is true for 16 and for 20 years. All other
results are reported without such a rule.

## 7. First look

The rules were made with the German wells of GEMS-GER (cases/germany, years 1992 to
2022, 56 districts), which are no test because they shaped the rules. Several
versions were tried there: other dates of the forecast (1 January), other numbers
of wells for each user and fixed instead of changing partners. With 1 January the
records said little about the goals, and the real prices were lost in the scatter.
The final version gives for Germany, one well, smallest sum:

    years  users  apparent                real                    checked                 apparent - real
    12     near    0.035 [ 0.028,  0.043]  -0.001 [-0.018,  0.011]  -0.005 [-0.034,  0.007]   0.036 [ 0.019,  0.059]
    12     far     0.109 [ 0.104,  0.121]   0.088 [ 0.047,  0.117]   0.103 [ 0.043,  0.130]   0.041 [-0.007,  0.062]
    16     near    0.028 [ 0.025,  0.038]   0.005 [-0.014,  0.015]  -0.001 [-0.017,  0.012]   0.028 [ 0.017,  0.043]
    16     far     0.111 [ 0.099,  0.130]   0.088 [ 0.073,  0.127]   0.125 [ 0.102,  0.136]   0.013 [-0.011,  0.053]
    20     near    0.026 [ 0.022,  0.031]   0.009 [-0.000,  0.020]   0.005 [-0.011,  0.018]   0.021 [ 0.012,  0.031]
    20     far     0.104 [ 0.094,  0.114]   0.103 [ 0.077,  0.119]   0.105 [ 0.096,  0.120]   0.009 [-0.011,  0.026]

Same first well, mean of the districts: one user with other years 0.112, two users
with the same years 0.190, two users with other years 0.056; median of the difference
between the second and the first 0.102 [0.048, 0.138].

The statements are expected to be harder to find in France, where there are fewer
districts and gaps in the records.
