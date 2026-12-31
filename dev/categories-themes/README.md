# Categories: theme, region and epoch

Branch `categories-themes`, started 2026-12-30. Aim: use methods for categorical data (mosaic
displays, correspondence analysis, loglinear models) to show the history of data visualization.

## Workflow

| Step | File |
|---|---|
| 1. Proposed codes, with doubtful ones marked | `1-propose-codes.R` → `themes-proposed.csv` |
| 2. Workbook to correct (stops if it exists, so corrections aren't lost) | `2-make-review-sheet.R` → **`milestone-themes.xlsx`** |
| 2b. Drop-down lists, with a note of the choices (already in the workbook) | `2b-dropdowns.ps1` |
| 3. Read the corrections (workbook closed) | `3-read-codes.R` → `themes.csv` |
| 4. Article, which reads `themes.csv` | `vignettes/articles/themes.Rmd` |

After correcting the workbook, run step 3 and knit the article again. **Its text describes the
provisional codes, so read it again then.** The numbers in it are computed, the conclusions aren't.

## Theme

The six themes of Friendly (2005), "What counts as a milestone?", also in the nomination form.
One main theme for each milestone, and an optional second one (decided 2026-12-30; all six kept).
The first codes are Claude's, from the tag lines and descriptions.

Decided with MF, 2026-12-31, going through the 68 doubtful ones (10 changed):

- Early maps and atlases: Forms.
- Graph paper: Technology for a new kind of paper, Dissemination for using or explaining it.
- Recording devices: Content, with Technology second (Southern, Muybridge, Marey, EEG).
- Software: Forms if it gave a new way to see data (PRIM-9, linked graphics, grand tours,
  Gapminder), Dissemination if a general tool (S, Lisp-Stat, ggplot2). This matters: with the
  first kind as Dissemination, that theme would stand out from 1975 on.

Checked milestones have "ok" or "changed" in `your_comment`.

Other candidates considered:

- **Keywords**: too thin. 252 of 335 are used once, and 58 milestones have none.
- **IMatch image categories**: mostly repeat subject and aspect, and link to only 168 milestones.
- **Kind of contribution** (innovation, precursor, extension): in the nomination form, not in the
  data. A judgment for MF.

## Region

From `milestone_region()`. 29 milestones had no location; 28 were filled in on 2026-12-31
(`fix-data.R`, section 16), and the regions agreed with those first proposed from where the authors
lived. `210` (Lapse of interest) has no place. `288` (Flanagan) is "North America" only: MF found no
definite source.

## Epoch

The epochs of `define_epochs()`, as an ordered category. Milestones before 1500 are counted in the
first epoch, and those from 2000 on in the last.

## To do

- [x] MF: check the 68 doubtful codes in `milestone-themes.xlsx` (2026-12-31).
- [x] MF: skim the other 229 (2026-12-31; 2 main themes and 2 second ones changed).
- [x] MF: check the 28 proposed regions (2026-12-31); locations now in the data.
- [ ] Read any further corrections, and revise the article.
- [ ] Put theme in the package: a field in the YAML files, a table like `milestone2aspect()`, and
      `by = "theme"` in `milestone_dates()` and `plot_milestone()`.
- [ ] Then the article could become a vignette (`vcd` and `ca` in Suggests).
- [ ] Add the article to `_pkgdown.yml` before building the site from this branch.
- [ ] Perhaps: subject x aspect x epoch mosaics; `ggmosaic2` versions once it is on CRAN.
