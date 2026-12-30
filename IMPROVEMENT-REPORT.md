# Improvement report: The Rise of the Machines, run in free software

| | |
|---|---|
| Study | The Rise of the Machines: Automation, Horizontal Innovation, and Income Inequality |
| Authors | David Hémous and Morten Olsen, 2022 |
| Version used | American Economic Journal: Macroeconomics 14(1), 179-223, https://doi.org/10.1257/mac.20160164 |
| Census score before | 3 of 6: code and data published, licensed software needed (MATLAB) |
| Census score after | 5 of 6: the study re-runs and matches Figure 3. The project lead decided on 22 December 2026 that the figure decides, not the 8.7 points of the text, which the run misses (section 5). Marks: "Octave with our stand-ins"; our driver; parameters as stored; processed data; baseline run "re-run in part" |
| Date | 22 December 2026 |
| Done by | Claude Opus 5.6 (runs, checks, this report), from a plan by Claude Fable 5.2, under the census project's improvement protocol. The stand-in functions come from an earlier run of the same day. A further Claude Opus 5.6 agent did the second check |
| Cost | 10.55 dollars at API list prices: 1.59 for the stand-in functions, 2.99 for the runs and checks, 5.97 for the second check, all of 22 December |

## 1. Summary
The authors published their programs for MATLAB, which needs a paid licence. This work adds five small replacement functions and a
short driver, so that the authors' own unchanged files run in GNU Octave, which is free. The model's predicted paths of the skill
premium, the labor share and labor productivity (Figure 3) come out within 0.003 percent of the authors' stored values.

| Figure 3, 25 points, 1963 to 2011 | Largest gap to the authors' stored figure | Largest gap to the printed figure |
|---|---|---|
| Panel A, skill premium | 0.003% | 1.1% |
| Panel B, labor share of GDP | 0.0002% | 0.5% |
| Panel C, GDP per employment | 0.003% | 0.7% |
| Panel D, equipment over GDP | 0.01% | 1.8% |

## 2. What the authors published
The article, two online appendices, and a package at openICPSR (project 120390, version V1) with MATLAB and Stata code, processed data,
part of the raw data, and the stored solutions and figures. On 22 December 2026 the authors' web pages (Olsen's site, Hémous's
university page) and three web searches gave no second copy and no version in other software. Two places were not checked: Olsen's
university page and a personal site of Hémous.

## 3. What was improved
- `standins/` (this and the other folders are in `improved/`): our replacements for the MATLAB functions `xlsread`, `vec2mat`, `optimoptions`, `fmincon` and `lsqnonlin`. The last one
  solves the model, a system of 140,028 equations in 140,025 unknowns. It uses a different method from MATLAB's.
- `code/sheets_to_csv.R`: turns the seven spreadsheets the programs read into plain text files.
- `code/run_530.m`: a driver that repeats the first three sections of the authors' main file. No file of the authors is edited.
- `code/gate*.m`, `code/compare.py`, `code/read_printed_figures.py`: the checks of section 4.
- `second_check/`: the tests added by a second agent, with one command, `second_check/run.sh`.

## 4. How it was checked
All checks were run by the census project's agents. A second agent ran the whole chain again from a clean folder, with identical
results, and added tests of its own. The rule, set before the run: at least 90 percent of the 25 points within 4 percent, and the same
direction, in each of panels A, B and C.

- **Baseline run against the authors' stored figure: passed.** All 25 points in every panel.
- **Run that matches only the first 30 years (Figure A1) against its stored figure: passed.** Same result.
- **Both runs against the printed figures: passed.** The markers were read from the vector drawing in the article. The printed data
  series reads back exactly, except at one point in panel A that the legend covers, so the reading is right.
- **What the rule can and cannot tell.** A flat line fails it in all three panels, and so does the best possible flat line. But the
  path the solver starts from, taken from the authors' package and not solved, already passes it (largest gaps 2.7, 1.1 and 1.6
  percent). So the rule alone does not show that the model was solved. The gap of 0.003 percent does.
- **No stored result is passed through: passed.** The stored solutions were wiped in a copy, keeping only their 18 parameters, and the
  stored figures were deleted. Both runs gave the same numbers to the last digit.
- **Other starting paths: two of three reach the same answer** (within 0.000005 percent): the authors' start with 5 percent noise, and
  the 30-year solution. From a flat start, which the authors' code also offers and their settings do not use, our solver did not
  finish in the 100 steps allowed. Whether MATLAB's does is not known.
- **The replacement functions on problems with a known solution: passed.** Eight bounded problems for `fmincon` and eight
  for `lsqnonlin`, one with 140,025 unknowns. The spreadsheet reader gives exactly the numbers MATLAB stored, for all seven files.
- **The authors' functions at their stored solutions: passed.** The equations hold (sum of squares 1.6e-14) and the matrix of
  derivatives agrees with finite differences. Three of 40 columns missed the tolerance at the planned step. Two pass with another step.
  The third comes to 1.3e-5 against 1e-5, and passes with a more exact difference formula, as do 47 other columns.
- **Spreadsheets: passed.** The data vector equals the authors' stored one exactly.
- **Labor supply path: fell short of its tolerance before 1963.** The gap is up to 0.05 percent, against 0.01 allowed. The data years
  are exact. Our curve fits the data slightly better. With the authors' stored path the result agrees to 0.000005 percent.
- **Steady state: missed as first written, passed when corrected.** The first test used another labor supply than the full solution does.
  A separate solver finds the same single solution from 60 random starts.
- **Repeat from a fresh copy: identical.** The stand-ins pass 54 tests. Each run solves the same system three times from the same
  start, as the authors' code does, so there are two distinct solves, not six.
- **Numbers in the article's text: three do not come out.** They do not come out of the authors' own stored solution either.

| Number in the text | Article | Our run | Authors' stored solution |
|---|---|---|---|
| Predicted fall in the labor share, points | 8.7 | 7.6 (7.7 to 2012) | 7.6 (7.7 to 2012) |
| Skill premium growth, 5-year window, peak | 1.31% in 1984 | 1.31% in 1983 | 1.31% in 1983 |
| The same, in 2005 | 0.52% | 0.44% | 0.44% |
| Share of automated products, 1963, 1986, 2012 | 2.5%, 20%, 64% | 2.5%, 19%, 63% | 2.5%, 19%, 63% |

The printed figure shows a fall of 7.8 points. The growth rows use a window centred on the year. The article does not say which it uses.
A window from three years before to one year after gives the peak in 1984, but 0.58 percent in 2005. No window tried gives both numbers.
The package also holds older solutions, with other parameters. Five of them give a fall of 8.3 to 8.9 points, and the one with an elasticity of
5.95 gives shares of 2.5, 20 and 64 percent. So these numbers may come from an earlier run of the authors. That is a guess, not a finding.

## 5. What it does not do
- It does not repeat the search for the parameters. The authors report about 180 hours for it, and their shipped settings skip it too.
- It starts from the authors' processed data. The skill ratio was not made again from the survey file. The equipment series cannot be,
  because one raw file is not in the package.
- It runs the main exercise and the 30-year exercise only, not the exogenous line of Figure 3 or the later figures.
- The baseline run stops after Figure 3 and Table 1 are saved, at line 497 of the authors' `main_file.m`. That line rounds typed-in
  numbers for an appendix table with a form of `round` that Octave lacks.
- The run does not give the 8.7 points of the text. The project lead knew this when ruling that Figure 3 decides. If the text decided, the score
  would be 4 of 6.

## 6. Choices the paper does not state
- **Which stored file is Figure 3.** The package's file `output/FiguresPaper/Figure3.fig` draws the 30-year run, because the second run
  writes over the first. The printed figure is closest to the baseline, and equals no stored file exactly.
- **Parameters as stored.** The printed Table 1 agrees with them (elasticity across products 5.86), except in the last digit of two values:
  0.011 against 0.01048, and 1.57 against 1.5750.
  This agreement says nothing about the run, because the run takes them as given. Only two values of the table are results of the model:
  the number of products and the share of automated products in 1963 (printed 10.3 and 0.02, our run 10.25 and 0.025).
- **Where the solver starts.** The authors' stored starting path, as their settings have it. It is the solution at slightly different
  parameters, so the solver is given a near start.
- The full list is in `improved/out/choices.tsv`.

## 7. How to get the data
Hémous, David, and Olsen, Morten. Data and code for "The Rise of the Machines: Automation, Horizontal Innovation, and Income Inequality".
Inter-university Consortium for Political and Social Research, openICPSR project 120390, version V1. https://doi.org/10.3886/E120390V1.
A free account is needed. The site makes the zip file at each download, so its checksum changes: this work checked the contents instead.
This repository holds no file of the package.

## 8. How to run it
GNU Octave 10.3.0, R 4.4.0 with readxl 1.4.3, Python 3.11 with SciPy 1.13.1 and PyMuPDF 1.27.2. About 8 minutes on a laptop, 1 GB of memory.

From the folder `improved/`:

    OCTAVE="octave-cli --norc" code/run_all.sh <package folder "Data", the one with README.pdf> [article.pdf]
    OCTAVE="octave-cli --norc" second_check/run.sh <the same folder>

Without the article, the comparison with the printed figures is left out. The second command also needs openpyxl.

The folder names in the authors' code differ in case from the real ones, so use a file system that ignores case (the default on a Mac).

## 9. Files
All in the folder `improved/`.
- `standins/` and `tests/`: the five functions and their tests.
- `code/`: the converter, the driver, the checks, and `run_all.sh`.
- `out/`: results. `out/figure3_panels.csv` has every point of both runs. The authors' values are not copied here. `code/compare.py` puts them beside
  ours when it runs on the package.
- `second_check/`: the added tests.
- `logs/`: the logs of every step.

## Note of 29 December 2026: the 10 percent match rule

On 29 December 2026 the project lead changed the census project's match rule: a re-run number matches when it is within 10 percent of the printed number and in the same direction. The condition that it also round to the printed digits was dropped, and a printed bound is compared as the printed number. The rules for a match stated in this file are those in force when it was written (within 4 percent, and in some cases rounding to the printed digits). Under the new rule the level of this study, 5 of 6, does not change.
