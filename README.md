# Improvement of "The Rise of the Machines: Automation, Horizontal Innovation, and Income Inequality" (Hémous and Olsen, 2022)

American Economic Journal: Macroeconomics 14(1), 179-223, https://doi.org/10.1257/mac.20160164.

**What was improved, and how it was checked: see the report, [IMPROVEMENT-REPORT.md](IMPROVEMENT-REPORT.md).**

This repository holds one improvement made by the census of quantitative analyses of AI and the US economy. The authors' programs need
MATLAB, which needs a paid licence. Five replacement functions and a short driver let the authors' own unchanged files run in GNU Octave,
which is free. It is not the authors' code. Everything is in `improved/`. It holds none of the authors' materials.

**Result.** The predicted paths of the skill premium, the labor share and labor productivity (Figure 3) come out within 1.1 percent of the
printed figure at all 25 points, and within 0.003 percent of the authors' stored values. Three numbers of the article's text do not come out,
and they do not come out of the authors' own stored solution either. The largest is the fall in the labor share: 8.7 points in the text, 7.6
here. The project lead decided on 22 December 2026 that the figure decides the match.

## Where to get the original materials

- **The article**: https://doi.org/10.1257/mac.20160164.
- **The authors' package** (MATLAB and Stata code, processed data, stored solutions): openICPSR project 120390, version V1,
  https://doi.org/10.3886/E120390V1. A free account is needed. The site makes the zip at each download, so its checksum changes.

## Running

GNU Octave 10.3.0, R 4.4.0 with readxl 1.4.3, Python 3.11 with SciPy 1.13.1, PyMuPDF 1.27.2 and openpyxl. The package is copied and never
changed. Use a file system that ignores case, the default on a Mac. From the folder `improved/`:

    OCTAVE="octave-cli --norc" code/run_all.sh <package folder, the one with README.pdf> [article.pdf]
    OCTAVE="octave-cli --norc" second_check/run.sh <the same folder>

Each command takes about 8 minutes. Without the article, the comparison with the printed figures is left out. The runs write the authors'
values to `package/` and to some files of `out/` for the comparison. These are in `.gitignore` and are not published.
