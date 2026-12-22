# dev/

Development notes and scripts for milestoneR. This folder is not part of the built package
(`^dev$` in `.Rbuildignore`).

The dated folders are finished pieces of work. They're kept for the record: what the problem
was, what was decided and why, and the scripts used along the way. Most of those scripts
assume they're run from the package root, and some refer to files or functions that have
since changed.

Ongoing work is tracked in [`issues/TASKS.md`](../issues/TASKS.md).

## Current

| File | What |
|---|---|
| `check-yaml-roundtrip.R` | Exports the package data to YAML, reads it back, and checks that all 12 tables are reproduced. Referenced in `NEWS.md` (0.4.0) and `data-raw/export-yaml.R`. |
| `data-fixes.md` | Problems found in the Milestones data (by the tests and since), and how each was fixed by `data-raw/fix-data.R`; open items first. |
| `future-enhancements.md` | Ideas for making the package more useful for research on the history of data visualization. |
| `interactive-timeline.md` | Replacing the SIMILE timeline of the Milestones website: what it does, the options (vis-timeline/timevis, TimelineJS, D3 focus+context, ...), and the D3 prototype, whose code is on the `timeline` branch (parked until there is a working copy of the site). Includes what to settle before merging that branch. |
| `subject-aspect-density.md` | Notes for a planned vignette, tentatively **"Visualizing History: Details Matter"**. Displays of milestones over time by subject and aspect, as alternatives to the dot plot in `vignette("visualizing-milestones")`: raincloud, binned dot plot, densities scaled by n, and shares over time. The point of the vignette: what each display shows and hides, and how much the picture depends on details of the method, such as scaling a density by n or not (shape vs. numbers), the bandwidth (the SJ bandwidth per class ranges from about 10 to 42 years, so some classes look peaky and others flat partly for that reason), boundary correction at the ends of the range, trimming, and few milestones in the early years. Script `subject-aspect-density.R`, figures in `subject-aspect-density/`. |
| `filter-design.md` | Design notes (not implemented) for selecting milestones and authors by attribute across the link tables (subject, aspect, epoch, place, author), e.g. `select_milestones()` / `select_authors()`, with the open decisions. |
| `admin-notes.md` | Ideas for an interface to add and edit milestones (see also the YAML files in `data-raw/yaml/`). |

## Folders

| Folder | When | Status | What |
|---|---|---|---|
| [`2026-01-03-data-fixes/`](2026-01-03-data-fixes/) | Jan 2026 | Done (0.3.0) | Getting the package working from the database `.csv` files: HTML entities to UTF-8, `"NULL"` strings to `NA`, missing datasets (aspect, subject, keyword), and the first tests of the accessor functions. Start with `milestoneR-plan.md`. |
| [`2026-01-04-print-search/`](2026-01-04-print-search/) | Jan 2026 | Done (0.3.0) | `print_milestone()` and its formats, the `cli` output, display of media items, and the `search_*()` functions. Start with `print-milestone-plan.md`. |
| [`2026-01-09-epochs/`](2026-01-09-epochs/) | Jan 2026 | Done (0.3.0; `get_epoch()` fixed in 0.4.1) | Design and implementation of `define_epochs()`, `epoch_boundaries()` and `get_epoch()`. Start with `epochs-design-summary.md`. |
| [`plots/`](plots/) | Jan 2026 | Partly done | `milestone-plots.md`: plan for plotting functions, based on the four plots in `mileyears-originals/`. The density plots and the subject/aspect dot plot are now in `vignette("visualizing-milestones")`, not as package functions. `plot-milestone-design.md` (Dec 2026): design for one `plot_milestone(type = ...)` function (dots, binned, density, lines, share, raincloud), with `milestone_dates()` and `milestone_density()`; ggplot2 and ggdist in Imports. |
| [`mileyears-originals/`](mileyears-originals/) | 2017–2022 | Reference | Plots of the milestones data made before this package existed: `mileyears4.R` (2020) and the figures `lifespan.png`, `milecatline.png`, `mileyears4.png`, `timespan.png`. |
