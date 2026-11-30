# Changelog

## Version 0.4.2

- New article on the package website, “Exploring Interactivity”
  (<https://friendly.github.io/milestoneR/articles/exploring-interactivity.html>).
  It describes the interactive timeline of the Milestones website
  (`https://www.datavis.ca/milestones/`), which is not working at
  present, and takes a first look at what can be done in R instead: an
  interactive dot plot of milestones by subject and aspect, made with
  `ggiraph`. Hovering over a point shows a summary and highlights the
  same milestone in both panels; clicking it shows the full entry from
  `print_milestone(result = "html")`; the plot can be zoomed.

- New vignette, “How To: Find Historical Graphs for Your Writing”
  ([`vignette("finding-graphs")`](https://friendly.github.io/milestoneR/articles/finding-graphs.md)),
  a task-oriented guide for writers and scholars: finding milestones by
  person, kind of graph, topic, period or place; getting images and
  links; references and BibTeX for citation; taking notes; and how to do
  in R what the website’s search box did.

- “Visualizing Milestones” has a new section: a dot plot of milestones
  over time by subject and by aspect, with the epochs labeled.

- That article is not a vignette: as a self-contained HTML file it is
  too large (over 9 MB) for CRAN. The packages it uses (`ggplot2`,
  `ggiraph`, `htmltools`, `jsonlite`) are listed in
  `Config/Needs/website`, not `Suggests`.

- README: install from R-universe
  (<https://friendly.r-universe.dev/milestoneR>); a list of the
  vignettes; references updated, with DOIs and links to
  <https://friendly.github.io/papers/>, a corrected entry for “A Brief
  History of Data Visualization” (2008), and new entries for
  Friendly (2008) “The Golden Age of Statistical Graphics”, the Rostock
  talk (2017), Friendly (2019) and Friendly & Wainer (2021).

- The pkgdown site’s Articles menu now lists the articles directly,
  without a separate index page.

- Development notes in `dev/` are reorganized into dated folders by
  topic (see `dev/README.md`), and ongoing work is tracked in
  `issues/TASKS.md`.

## Version 0.4.1

- New vignette, “Visualizing Milestones”
  ([`vignette("visualizing-milestones")`](https://friendly.github.io/milestoneR/articles/visualizing-milestones.md)),
  which reproduces Figs. 5 and 6 of Friendly (2005), “Milestones in the
  history of data visualization: A case study in statistical
  historiography”: density plots of milestone dates, with the epochs
  marked, and the comparison of Europe with North America. The “Getting
  Started” vignette already referred to it.

- Fixed:
  [`get_epoch()`](https://friendly.github.io/milestoneR/reference/get_epoch.md)
  returned `NA` for a year equal to the start of the last epoch (e.g.
  1975 for the default epochs), dropping 7 milestones from any count by
  epoch. Epochs are now documented as `[start, end)`, and the code is
  vectorized.

## Version 0.4.0

- New
  [`export_milestones_yaml()`](https://friendly.github.io/milestoneR/reference/export_milestones_yaml.md)
  writes the whole Milestones database to plain-text YAML files: one
  file per milestone (`milestones/<slug>.yaml`), plus `authors.yaml`,
  `references.yaml` and `vocabulary.yaml` (aspects, subjects, keywords).
  Within a milestone file, authors, references and keywords are given by
  name or key rather than integer id, so the files are easy to edit and
  to keep under version control.

- New
  [`read_milestones_yaml()`](https://friendly.github.io/milestoneR/reference/read_milestones_yaml.md)
  reads such a folder back into the package’s tables, checking that
  every author, reference, keyword, aspect and subject that a milestone
  names exists. Reading back the export reproduces all 12 tables
  (checked in `dev/check-yaml-roundtrip.R`).

- All 297 milestones are exported to `data-raw/yaml/` (by
  `data-raw/export-yaml.R`). These files are intended to become the
  editable source of the package data, replacing the MySQL database at
  datavis.ca.

- The export also cleans up some problems in the data: duplicate rows in
  the link tables (4 in `milestone2keyword`, 2 in
  `milestone2reference`), links to authors not in `author` (`aid` 1 =
  “Unknown”, and a deleted `aid` 45), the aspect/subject `0` placeholder
  for one milestone, a duplicated `bibtexkey` (`Ocagne:1885`), CRLF line
  endings, and the MySQL “zero date” `0000-00-00`.

- `yaml` is now imported.

- Fixed: after
  [`library(milestoneR)`](https://github.com/friendly/milestoneR),
  accessor functions such as
  [`milestone()`](https://friendly.github.io/milestoneR/reference/milestone.md),
  [`aspect()`](https://friendly.github.io/milestoneR/reference/aspect.md),
  [`keyword()`](https://friendly.github.io/milestoneR/reference/keyword.md),
  [`reference()`](https://friendly.github.io/milestoneR/reference/reference.md)
  and
  [`mediaitem()`](https://friendly.github.io/milestoneR/reference/mediaitem.md)
  failed with “could not find function”, because the lazy-loaded
  datasets of the same names masked them. `LazyData` is now `false`. The
  accessors load their data themselves, so get the data with
  [`milestone()`](https://friendly.github.io/milestoneR/reference/milestone.md)
  etc. (or `data(milestone, package = "milestoneR")`).

- Examples use base R ([`subset()`](https://rdrr.io/r/base/subset.html),
  [`split()`](https://rdrr.io/r/base/split.html)) instead of `dplyr`.
  The
  [`authors()`](https://friendly.github.io/milestoneR/reference/authors.md),
  [`keyword()`](https://friendly.github.io/milestoneR/reference/keyword.md)
  and
  [`milestone()`](https://friendly.github.io/milestoneR/reference/milestone.md)
  examples are no longer wrapped in `\dontrun{}`, so `R CMD check` now
  runs them. `R CMD check` is clean (0 errors, warnings and notes).

- TODO: read additions/edits from a simple tagged-text format (as in
  `statquotes`), e.g. `read_milestones_txt()`.

## Version 0.3.0

- Re-design to use the `.csv` files from the Milestones Project database
  directly in the package, rather than using any DBI stuff
- Fixed HTML entities to use latin1 / utf8 encoding in the Milestones
  .RData files.
- Added missing aspect/subject/keyword datasets
- All data tables now available via accessor functions like
  [`authors()`](https://friendly.github.io/milestoneR/reference/authors.md),
  [`milestone()`](https://friendly.github.io/milestoneR/reference/milestone.md)
- Added
  [`print_reference()`](https://friendly.github.io/milestoneR/reference/print_reference.md),
  print_author()\` w/ output to text, html, markdown, bibtex
- Implement
  [`print_milestone()`](https://friendly.github.io/milestoneR/reference/print_milestone.md)
  method with helper functions
- Added search\_\* functions
- Display media items \[link\|image\] in the print method
- Added CLI output support to
  [`print_milestone()`](https://friendly.github.io/milestoneR/reference/print_milestone.md)
  via `result = "cli"` parameter for enhanced console output with
  clickable links
- [`print_milestone_cli()`](https://friendly.github.io/milestoneR/reference/print_milestone_cli.md)
  is now a convenience wrapper around `print_milestone(result = "cli")`
- Fixed NULL values in references and milestones tables: NULL -\> NA
- Converted roxygen documentation to use markdown, via
  [`roxygen2md::roxygen2md()`](https://roxygen2md.r-lib.org/reference/roxygen2md.html)
- Added “Getting Started” vignette demonstrating search, filter, and
  print functions
- Added functions to work with “epochs” in history

## milestoneR 0.0.0.9000

- Initial package, with database files (`data-raw/`) and R datasets
  (`data/`)
- Added a `NEWS.md` file to track changes to the package.
