# record-worth

MATLAB program and results of the manuscript *Do users of an aquifer need different monitoring wells? Software that
tests what sharing costs* by D. Zeqiraj.

Several users of an aquifer want to foresee different levels: a waterworks the lowest one, towns the highest one,
farmers the mean of the summer. The program chooses the records that serve them best, one plan for each user and
three shared plans for all. Then it tells what sharing costs with the runs or years at hand. A small number of them can
invent such a cost or hide it. For this reason the whole choice is repeated without each run or year.

- Users, goals, places and the structure of the data files are described in tables, not in code.
- Members of the ensemble are model runs or years of measured levels.
- The shared plans are: smallest sum of all errors, best for the user served worst, and the own records of the users
  put together (combined). Plans that cost the same are compared.
- The advised plan is the cheapest shared plan whose cross-validated error lies within one standard error of the
  smallest.
- The price of sharing is reported three ways: apparent, cross-validated, and with its standard error.
- The statement is one of three: cost shown, small cost shown, not decided. It is given for all users together and for
  each of them.

## Requirements

The code is written for MATLAB R2016b or later and needs no toolbox. It was run and tested in GNU Octave 8.4, with one
thread for each program. The stored results come from these runs.

## First steps

    wo_plan_case('cases/coast')

plans loggers for a waterworks, farmers and a nature agency at a coast, from 100 stored model runs. It takes about
20 seconds. The results are in `cases/coast/plan`:

| File | Content |
|---|---|
| `summary.txt` | the main numbers and the statement in plain words |
| `records.csv` | the chosen records of all plans, in their order |
| `errors.csv` | apparent and cross-validated error of every user with every plan |
| `price.csv` | price of sharing for every amount of money and every shared plan, with standard error and statement |
| `forecast.csv` | forecasts of the goals with the advised plan, if the settings name a year |
| `plan.json` | all numbers in one file |

    wo_run_tests

repeats the tests of the program in about a minute. The last of them puts mistakes into the tables, which the program
has to find.

## A case of your own

Copy a folder in `cases` and change its tables. An empty cell or a missing column means the standard value.

`settings.csv` has the columns `name` and `value`:

| Name | Meaning |
|---|---|
| `month` | the forecast is made on the first day of this month |
| `first_year`, `last_year` | years of the forecasts that are the members; not needed for model runs |
| `most_cost` | largest total cost of a plan (4); if all records cost the same, plans with 1, 2, 3, ... records are compared up to it |
| `small` | price of sharing that does not matter to the users (0.05) |
| `sure` | number of standard errors that a statement needs (3) |
| `near` | the cheapest shared plan within this number of standard errors of the smallest error is advised (1) |
| `forecast_year` | year for which the goals are forecast with the advised plan |
| `places_file`, `place_column`, `x_column`, `y_column` | another table instead of `places.csv`, and names of its columns |
| `more_places` | second table with further columns for some of the places |
| `x_from`, `x_to`, `y_from`, `y_to`, `only` | part of the places that is used, see the rule for conditions below |

`places.csv` has the columns `place`, `x`, `y` and any others, such as land use, height or a limit.

`sources.csv` has one row for each file or group of files:

| Column | Meaning |
|---|---|
| `layout` | `rows`: one line for each reading; `file`: one file for each place, with `*` for its name; `json`: list of a data service; `runs`: one line for each model run |
| `file`, `separator` | name of the file; character between its columns |
| `file_column` | column of the places with the text that stands for `*` |
| `variable` | name of the quantity, used by the other tables |
| `place`, `time`, `value` | names of the columns in the file (`#1` is the first column) |
| `time_format` | such as `yyyy-mm-dd` or `dd.mm.yyyy` |
| `factor`, `offset` | value = factor x reading + offset; the offset is a number or a column of the places |
| `flag`, `keep` | column with a mark, and the mark of good readings |
| `items` | for model runs: table that gives place, variable and month of every column |

`records.csv` lists what can be planned, `goals.csv` what the users want to know:

| Column | Meaning |
|---|---|
| `name` or `user` | name of the record; user of the goal |
| `place` | `*` for all, a name, several names with a vertical line between them, or a condition on a column such as `official=yes` or `CLC_18=12\|18` |
| `variable` | quantity of the table `sources.csv` |
| `from`, `to` | months counted from the date of the forecast: -1 to 0 is the month before, 0 to 6 the six months after |
| `step` | records only: `all` for one mean, `month` for monthly means |
| `error`, `cost` | records only: standard deviation of the instrument, cost |
| `what` | goals only: `mean`, `min` or `max` |
| `weight`, `limit` | goals only: weight of the user (equal); number or column of the places for the chance of a low level |

Records and goals with gaps in more than one tenth of the years are left out, and the summary says how many. If the
structure of the data changes, a second row in `sources.csv` is enough. When new years arrive, change `last_year` and
run the program again. The folder `cases/formats` shows the same levels in four structures.

The program reads the four layouts above and nothing else. Numbers need a decimal point. Dates must contain the year
with four digits and the month with two, at fixed places. A list in JSON must be flat. Every mistake that is found in
the tables stops the program with a message that names the table, the row and the word.

## One user and runs of your own

    addpath src
    s = wo_report(G,z,r)

returns the apparent and the cross-validated worth of a single record. `G` contains the record of every run without
the errors of the instrument (one row for each run), `z` the quantity to be forecast and `r` the variance of the
errors of the instrument.

## Running

    wo_run_all

repeats everything. The programs can also be run one by one from this folder:

| Program | Computes | Article | Minutes |
|---|---|---|---|
| `wo_run_theory` | formulas for two plans against simulated numbers | 3.2, Fig. 1 | 1 |
| `wo_run_tests` | tests of the program | 4.5, Table 3 | 1 |
| `wo_run_aquifer` | 20,000 runs of the flow model (kept in the folder `work`), one user of the coast | 5.1, Appendix C | 22 |
| `wo_run_wells` | tests with one user at 2807 German wells | 5.1, Appendix D | 10 |
| `wo_run_further` | further analysis of these wells, made after the tests and not part of their plan | | 38 |
| `wo_run_checks` | flow model against exact solutions and a finer grid, leave-one-out errors against separate updates | Appendices A, C | < 1 |
| `wo_run_users` | three users of the coast, with 25 to 400 runs | 5.2, Table 4 | 90 |
| `wo_run_first` | the same for one shared logger, with 2000 ensembles of every size | 5.2 | 20 |
| `wo_run_pairs` | formulas for two plans against ensembles of the flow model | 3.2, 5.2 | 1 |
| `wo_run_costs` | shared plans of the coast that cost the same; best plans of all runs | 5.3, Fig. 6 | 80 |
| `wo_run_districts('germany')`, `wo_run_districts('france')` | districts with neighbours and users far apart | 5.4, Table 5 | 14, 5 |
| `wo_run_ried` | four users in the Hessian Ried, plan and yearly forecasts | 5.5, Table 6 | 2 |
| `wo_run_text` | differences, means and shares given in the text | all sections | < 1 |
| `wo_figure1` to `wo_figure10`, `wo_graphical_abstract` | figures, in the folder `figures` | | < 1 |
| `wo_run_fetch_france` | downloads the French levels again; not part of `wo_run_all` | 5.4 | |

The minutes were measured on one processor core. The results are stored in `results`, and every computed number of the
article is taken from these files. `wo_run_text` and the figures read them, so that they can be run without the data
of the German wells. The random numbers start from fixed seeds, and the generator is part of the code (`wo_rand`), so
that every run returns the same numbers. In GNU Octave, the figures need the graphics toolkit `qt`.

## Folders

| Folder | Content |
|---|---|
| `.` | programs of the table above, and `wo_plan_case` |
| `src` | functions; each begins with a description of what it does |
| `cases` | tables of the cases `coast`, `formats`, `france`, `germany` and `ried` |
| `data` | outlines and rivers for the maps, list of the French stations, comparison values of pyEMU |
| `notes` | rules of the tests with measured levels, fixed before these tests were run |
| `results` | results as JSON files |

The checksums of the rules, the programs and, for France, the data were taken before the tests. The author made them,
no other office has dated them. They show that the files are still the same:

    sed 1d notes/field_test_plan.sha256 | sha256sum -c
    sed 1d notes/shared_test_plan.sha256 | sha256sum -c

## Results

| File in `results` | Content |
|---|---|
| `theory`, `pairs` | formulas for two plans against simulated numbers and against ensembles of the flow model |
| `tests` | largest differences of the tests, messages for the mistakes in the tables |
| `users_exact` | three users of the coast, from all 20,000 runs |
| `users_25` to `users_400` | the same from small ensembles: `price` is records x rules (smallest sum, worst-served user) x ensembles x kinds (apparent, real, cross-validated) |
| `first_25` to `first_400` | one shared logger from 2000 ensembles: means of `price` (rules x kinds) with their standard errors, `gap` between the cross-validated and the real price, shares of the statements |
| `costs_25` to `costs_400`, `costs_exact` | two shared plans that cost the same: `together` (smallest sum) and `combined`, loggers x ensembles x kinds; `advice` compares two rules for the choice of the plan; `best` holds the best plans of all runs |
| `districts_germany`, `districts_france` | `result` for plans from 12, 16 and 20 years, `arm` for neighbours and users far apart; see `wo_run_districts` |
| `ried` | yearly forecasts from 2007 to 2022, plans with other weights; the plan from all years is in `cases/ried/plan` |
| `aquifer_...`, `field_...`, `further_...` | one user; the first lines of `wo_reference`, `wo_network`, `wo_spread`, `wo_other_ways`, `wo_example_wells`, `wo_well_map` and `wo_standin_spread` describe the files |
| `checks`, `text_values`, `text_users`, `wells_map` | tests of the flow model, derived numbers of the text, positions of the German wells |

In `field_records` and in the files of the instruments, a row of `worth` gives the apparent, the real, the corrected
and the cross-validated worth.

## Names

The plans of the tests and their programs were completed before the tests and have not been changed since. The combined
plan, the repeated choice, the comparison at equal cost and the rule of one standard error for the size of a network were
added after them. This rule was chosen after its first results were known (Section 5.3). Some names differ from the terms
of the article:

| Name in the plans, the programs and the results | Term of the article |
|---|---|
| `claimed`, `seen` | apparent |
| agreement, conflict (in the rules of the tests) | small cost shown, cost shown |
| `together` | plan with the smallest sum, or the combined plan |
| `left out`, `left`, `checked` | cross-validated |
| `met` | real |
| `doubt` | standard error |
| `near`, `far` | neighbours, users far apart |
| `rule` 1 and 2 | smallest sum, best for the user served worst |
| `factor` | noise factor |
| `standin` | substitute well |
| `exact` | value from all runs together |

## Data

**Germany.** The groundwater levels are those of the data set GEMS-GER, version 5 (Ohmer, 2026), under the licence CC
BY-NC-ND 4.0. They are not part of this repository. `wo_run_all`, `wo_run_wells`, `wo_run_further`, `wo_run_ried` and
`wo_run_districts('germany')` need the file `GEMS-GER_data.zip` (338 MB, MD5 b0557b9c74085d99b28958fa8accc9aa) from
https://doi.org/10.5281/zenodo.24277110. It has to be unpacked into `data/gems_ger`, so that the folders `dynamic` and
`static` stand directly in it. `results/wells_map.json` gives the positions of the wells, rounded to 1 km, and
`results/further_example.json` the levels of two wells. These numbers stay under the licence of the data set.

**France.** `cases/france` contains monthly means and lowest readings, `cases/formats` daily levels of three wells.
They were computed from the national groundwater database ADES, read through the service Hub'Eau
(https://hubeau.eaufrance.fr/page/api-piezometrie) on 27 December 2026. Licence Ouverte / Open Licence, Etalab.

**Hessian Ried.** `cases/ried/reference_wells.csv` gives target and lower limit of official reference wells, from the
pages of the Hessian Agency for Nature Conservation, Environment and Geology (HLNUG).

**Maps.** `germany_outline.csv`, `france_outline.csv` and `ried_rivers.csv` come from Natural Earth (public domain,
https://www.naturalearthdata.com). Their columns are the number of the part, the kind, longitude and latitude.

**pyEMU.** `data/pyemu_coast.csv` contains the errors of three users with each of 80 loggers, computed with pyEMU 1.7.0
(White et al., 2016) from the 100 runs in `cases/coast`. The class `Schur` was used. Every run is a parameter with the
prior variance 1, the sensitivities are the deviations of the runs from their mean, divided by the root of 99, and the
covariance of the errors holds the variance of the instrument. The function `get` picks the observations of one logger,
and `posterior_forecast` returns the variances of the goals, which are divided by the variance without a logger.

## References

Ohmer, M., 2026. GEMS-GER: A Machine Learning Benchmark Dataset of Long-Term Groundwater Levels in Germany with
Meteorological Forcings and Site-Specific Environmental Features, version 5 [dataset]. Zenodo.
https://doi.org/10.5281/zenodo.24277110

Ohmer, M., Liesch, T., Habbel, B., Heudorfer, B., Gomez, M., Clos, P., Nölscher, M., Broda, S., 2026. GEMS-GER: a
machine learning benchmark dataset of long-term groundwater levels in Germany with meteorological forcings and
site-specific environmental features. Earth System Science Data 18 (1), 77–95. https://doi.org/10.5194/essd-18-77-2026

White, J.T., Fienen, M.N., Doherty, J.E., 2016. A Python framework for environmental model uncertainty analysis.
Environmental Modelling & Software 85, 217–228. https://doi.org/10.1016/j.envsoft.2016.08.017

## Licence

MIT for the code (`LICENSE`). The data keep the terms of their sources.
