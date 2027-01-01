# Changelog

## Version 0.5.1

To be the first CRAN release. 0.5.0, sent to CRAN on 2026-12-29, did not
go through; this version has all of its changes, and those below.

### Documentation

- New article on the website, “Themes in the History of Data
  Visualization”: a classification of the milestones by theme, and how
  the themes changed over time.

### Data fixes

- The palaeolithic map of Abauntz was dated 0; now 11710 BC (13,660
  calBP), which makes it the earliest milestone. Its slug is now
  “11710BCUtrilla”.

- Settings pasted from Word removed from the description of the
  Antikythera mechanism.

- Chladni’s place of death, “Wrocław”, was garbled.

- Dupin’s choropleth map was included twice, under 1819 and 1826. The
  1819 entry, which was marked as deprecated, is removed, leaving 296
  milestones.

- Locations added for 28 of the 29 milestones that had none, so that
  [`milestone_region()`](https://friendly.github.io/milestoneR/reference/milestone_region.md)
  and the plots by region include them. The Phillips curve (1958) is now
  in London, not New Zealand.

- Ortelius was born and died in Antwerp, Belgium, not France.

- The Peutinger map was dated 366-335 BC; it is AD 335-366. Its slug is
  now “335Peutinger”.

## Version 0.5.0

Not released on CRAN. 0.4.2, submitted to CRAN on 2026-12-01 and tagged
`v0.4.2`, was not accepted; this version includes the changes since
then.

- The examples now run: none is wrapped in `\dontrun{}`. The example of
  reading a folder of YAML files with
  [`milestone_record()`](https://friendly.github.io/milestoneR/reference/milestone_record.md)
  exports one to a temporary folder first. `export_milestones_yaml(dir)`
  in the examples has `overwrite = TRUE`, so they can be run again.

- [`vignette("visualizing-milestones")`](https://friendly.github.io/milestoneR/articles/visualizing-milestones.md):
  the dot plot by subject and aspect restores the graphical parameters
  ([`par()`](https://rdrr.io/r/graphics/par.html)) it changes.

- New
  [`plot_milestone()`](https://friendly.github.io/milestoneR/reference/plot_milestone.md):
  milestones over time, for all milestones or by subject, aspect, region
  or a grouping of your own, as ggplot2 plots, of six types: `"lines"`
  (densities overlaid, as milestones per year), `"density"` (one density
  per group, in rows), `"dots"` (every milestone, jittered), `"binned"`
  (every milestone, stacked in bins), `"raincloud"` (density above
  binned dots) and `"share"` (each group’s share over time, faded where
  it rests on few milestones). Densities are scaled by count, as
  densities, or to their own maximum (`scale`), with one bandwidth for
  all groups by default. Several bandwidths can be compared in one plot
  (`bw_by = c("group", "common")`, `bw = c(10, 30)`). The epochs are
  marked, with their names along the top.

- `plot_milestone(type = "dots", interactive = TRUE)`: an interactive
  dot plot (ggiraph). Hovering over a dot shows the milestone’s date,
  tag line, authors and location; clicking it shows the full entry in a
  box under the plot (`details = TRUE`). Works in the RStudio viewer, a
  browser, and HTML documents. ggiraph, htmltools and jsonlite are
  suggested.

- New
  [`geom_epochs()`](https://friendly.github.io/milestoneR/reference/geom_epochs.md):
  epoch boundaries and names, to add to any ggplot of years. The names
  of narrow epochs are drawn smaller so that they don’t run together
  (`panel_width`, also an argument of
  [`plot_milestone()`](https://friendly.github.io/milestoneR/reference/plot_milestone.md)).

- New
  [`plot_author()`](https://friendly.github.io/milestoneR/reference/plot_author.md):
  the lives of milestone authors, with the same epochs and colours, in
  three types: `"lifespans"`, a line for each author from birth to death
  with their milestones as dots, after Priestley’s *Chart of Biography*
  (1765), with lives packed into shared rows and a panel for each group;
  `"distribution"`, their ages at death, by group; and `"age"`, their
  ages at their milestones over time. Authors still living have lines to
  the present, ending in an arrow; organizations are left out.

- [`geom_epochs()`](https://friendly.github.io/milestoneR/reference/geom_epochs.md)
  now draws the epoch names as text layers, which also work in faceted
  plots.

- [`milestone()`](https://friendly.github.io/milestoneR/reference/milestone.md),
  and
  [`search_milestones()`](https://friendly.github.io/milestoneR/reference/search_milestones.md),
  [`search_keywords()`](https://friendly.github.io/milestoneR/reference/search_keywords.md)
  and
  [`search_authors()`](https://friendly.github.io/milestoneR/reference/search_authors.md)
  with `output = "data"`, now return a data frame of class `milestones`
  (still a tibble), with methods:
  [`print()`](https://rdrr.io/r/base/print.html) lists the milestones
  one line each (id, date, tag line),
  [`summary()`](https://rdrr.io/r/base/summary.html) counts them by
  epoch, subject, aspect and region, and
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) calls
  [`plot_milestone()`](https://friendly.github.io/milestoneR/reference/plot_milestone.md).
  The class stays when rows are subset. See
  [`?milestones`](https://friendly.github.io/milestoneR/reference/milestones.md).

- Data and densities for these plots (design in
  `dev/plots/plot-milestone-design.md`):

  - New
    [`milestone_dates()`](https://friendly.github.io/milestoneR/reference/milestone_dates.md):
    the dates of milestones, grouped by subject, aspect, region, a
    column, a vector, or a named list of milestone ids, as the data for
    plots over time.

  - New
    [`milestone_density()`](https://friendly.github.io/milestoneR/reference/milestone_density.md):
    densities of those dates on a common grid of years, also as
    milestones per year and as each group’s share. One bandwidth for all
    groups by default (`bw_by = "common"`), or one for each group;
    boundary correction at the ends of the range of years, with
    [`ggdist::density_bounded()`](https://mjskay.github.io/ggdist/reference/density_bounded.html).

  - New
    [`milestone_region()`](https://friendly.github.io/milestoneR/reference/milestone_region.md):
    Europe, N. America or Other, from a milestone’s location, as in
    [`vignette("visualizing-milestones")`](https://friendly.github.io/milestoneR/articles/visualizing-milestones.md).

  - New
    [`author_dates()`](https://friendly.github.io/milestoneR/reference/author_dates.md):
    the lives of milestone authors, one row per author: years of birth
    and death (from `lived`, including years BC), lifespan, whether
    still living, the dates of their milestones, and a group (country or
    region of birth, or the subject or aspect of their milestones).
    Organizations, whose `lived` gives when they were founded, are left
    out by default. It is the data for a coming
    [`plot_author()`](https://friendly.github.io/milestoneR/reference/plot_author.md).

  - `ggdist` and `ggplot2` are now imported; `patchwork` is suggested.

- The package now has tests (`testthat`, edition 3): data integrity of
  the 12 tables, epochs, the `get_milestone_*()` and `search_*()`
  functions, the YAML round trip
  ([`export_milestones_yaml()`](https://friendly.github.io/milestoneR/reference/export_milestones_yaml.md)
  /
  [`read_milestones_yaml()`](https://friendly.github.io/milestoneR/reference/read_milestones_yaml.md)),
  and printing, with snapshot tests of the printed output. Known
  problems in the data are listed in the tests, so that any new one
  makes them fail. Problems found are listed in `dev/tests.md`
  (functions) and `dev/data-fixes.md` (data).

- Nominations of new milestones are open, through a GitHub issue form;
  see `.github/CONTRIBUTING.md`. Templates for writing a new milestone,
  author or reference as YAML are in `data-raw/templates/`. The
  Milestones data (`data-raw/yaml/`) are licensed under CC BY 4.0
  (`data-raw/yaml/LICENSE.md`); the package code remains GPL-3.

- New
  [`milestone_record()`](https://friendly.github.io/milestoneR/reference/milestone_record.md):
  the editor’s view of one milestone, by id or slug, from the package
  data or from a folder of YAML files. It shows every stored field, the
  linked authors, references, keywords, aspects and subjects by their
  keys, the media items and credit, with flags for problems: no location
  or image, no `added` or `modified` date, an unknown key, an HTML
  entity or LaTeX markup left in the text, a quotation mark without a
  partner, a link with a file path. Its
  [`print()`](https://rdrr.io/r/base/print.html) method fits one screen.
  It is the first step towards an editing app
  (`issues/admin-editing.md`).

- [`read_milestones_yaml()`](https://friendly.github.io/milestoneR/reference/read_milestones_yaml.md)
  reads credit for contributors (`contributors:` and `nomination:` in a
  milestone file) into an extra table, `contributor`.

- `export_milestones_yaml(overwrite = TRUE)` now removes milestone files
  left from an earlier export that are no longer in the data, e.g. the
  file under a milestone’s old slug when the slug changes. Before, they
  stayed, and would have been read back as extra milestones.

- `print_milestone(result = "md")`: the Location, Keywords, Subjects and
  Aspects lines are now separate paragraphs, so they no longer run
  together when the markdown is rendered.

- HTML output of
  [`print_milestone()`](https://friendly.github.io/milestoneR/reference/print_milestone.md),
  [`print_author()`](https://friendly.github.io/milestoneR/reference/print_author.md)
  and
  [`print_reference()`](https://friendly.github.io/milestoneR/reference/print_reference.md)
  now escapes `<`, `>` and `&` in the text
  (e.g. `Statistics &amp; Graphics`). HTML entities in the text, such as
  `&egrave;`, are kept as they are.

- References are printed the same way in every format (`"text"`, `"md"`,
  `"html"`, and in `print_milestone(result = "cli")`), differing only in
  markup: an article or chapter title in quotes, a book title in italics
  (`_..._` in plain text); the journal, or “In:” and the book title for
  a chapter; then editor, volume and number, pages, place and publisher,
  and the note. Place and publisher are now shown for every type of
  reference that has them (before, not for articles), and a part ending
  in a period (e.g. an author “John, V.”) no longer gets a second one.
  An edited volume with no author leads with its editor(s), e.g.
  “Thrower, N. J. W. (Ed.). (1981). *The Three Voyages of Edmond Halley
  …*”.

### Data fixes

The corrections are made by a script, `data-raw/fix-data.R`, which runs
after the tables are built from the database files; each fix there gives
the old and new values and the reason or source. The YAML files in
`data-raw/yaml/` are re-exported to match. The fixes apply equally to
the database behind the Milestones website.

- Duplicate rows dropped from the link tables: `milestone2aspect` (mids
  58, 201), `milestone2reference` (mids 149, 152) and
  `milestone2keyword` (mids 107, 203, 229, 273).

- Rows for mid 297, an empty draft that is not in
  [`milestone()`](https://friendly.github.io/milestoneR/reference/milestone.md),
  dropped from `milestone2subject` and `milestone2aspect`.

- HTML entities left in 17 text fields decoded, e.g. the author names
  “Lumière” and “Süssmilch” are now “Lumière” and “Süssmilch”.

- Birth or death dates of 24 authors corrected. 20 were real dates whose
  parts had been scrambled when stored (e.g. Abbott’s death date was
  2010-12-26; it is 1926-10-12); the others had a wrong digit (Jacob
  Bernoulli, Lallemand, Mulhall) or a wrong `lived` (Buache, Kruskal).
  Kruskal’s birth date and Harman’s death date added.

- “Harmon” corrected to Harry H. Harman (author, media title, and the
  slug, now “1944Harman”).

- Links to authors that don’t exist (`aid` 1, “Unknown”, and `aid` 45)
  removed where the author is unknown (11 milestones), or corrected:
  “1933Neurath” and “1798Senefelder” now have Otto Neurath and Aloys
  Senefelder as authors, and “1975Census” the U.S. Bureau of the Census.

- New author, the International Statistical Congress (1853-1876), for
  “1857ISI” and “1857aISI”.

- “1927Thurstone” had no aspect; now Statistics & Graphics.

- Subject Human, not Mathematical, for three U.S. government chartbooks
  and atlases of social and economic data, as for “1976USCensus”:
  “1973USBudget”, “1974USCensus” and “1975Census”.

- Abbott’s *Flatland* (1884) removed as a reference of “1701Halley”,
  “1798Senefelder” and “1960sFisher”, where it doesn’t belong. A bug in
  the old admin pages had replaced their references by it: editing a
  milestone silently swapped a book reference with no author for the
  first book in the list. The lost references are restored:
  Thrower (1981) for “1701Halley” and Tomlinson & Petchenik (1988) for
  “1960sFisher”; and Senefelder (1819) is added for “1798Senefelder”.

- A duplicate reference dropped: d’Ocagne (1885) was entered twice, with
  the same BibTeX key.

- Quotation marks: 85 quotations closed TeX style with two single
  quotes, as in `"Histories''`, now close with a double quote (43
  descriptions, 7 notes, 15 media titles and a tag). Three were
  mismatched: the quote in “1869Minard” (“the best graphic ever
  produced”) was never closed, the one in “1869Zeuner” closed outside
  its parenthesis, and “1637Fermat” had stray quotes. Found by
  [`milestone_record()`](https://friendly.github.io/milestoneR/reference/milestone_record.md).

- Four links to files on datavis.ca had the images folder put in front
  of their address, so they pointed nowhere (“1844Minard”, “1854Guerry”,
  “1869Minard”, “1885Levasseur”). Now corrected, from a backup of the
  site.

- LaTeX left in references removed: `\emph{}`, `\'`, `` \` ``, and
  `\Loc{}` (now “Location: …”), in the references of “1603Nautonier”,
  “1679Adams”, “1741Sussmilch”, “1786Playfair” and “1869Minard”. The
  title of Minard’s 1869 map, cut off at a LaTeX cedilla, is completed
  (“… de l’armée française dans la campagne de Russie 1812-1813”), and a
  stray quote and comma removed from the end of a title (Fowlkes, 1969).

- Citations left from LaTeX as `cite{key}` in 14 descriptions are now
  written author-year, e.g. “(Winchester, 2001)”. Words run together in
  10 notes, descriptions and media titles are separated, e.g. “a
  mothflew into one of the relays” in “1944Aiken”.

- Accents restored where a LaTeX backslash had been lost: Léon Lalanne
  (was “L’eon”) as the author of two references, “Répartition” and “où”
  in a title by de Martonne, the journal *Annales de Géographie*, and
  “Découverte” in a media title.

- Authors’ lives, checked while preparing plots of lifespans: Richard A.
  Becker, of Bell Labs and the S language, had the dates and places of
  birth and death of Richard Becker the German physicist (1887-1955);
  these are removed. Johann Heinrich Schulze died in 1744, not in 1687,
  the year he was born. Ten authors recorded as living have died, and
  their years (and dates, where known) are added: Hans Rosling (2017),
  Stephen Fienberg (2016), Leland Wilkinson (2021), Herman Chernoff
  (2026), Alfred Inselberg (2019), Niels Keiding (2022), Robert Spence
  (2024), Vincent Barabba (2026) and Carol Newton (2014); and Armand
  Joseph Frère de Montizon, recorded as “1788-”, lived 1790-1859 (BnF).
  The 1782 *table poléométrique* is by Charles-René de Fourcroy
  (1715-1791), not the Charles de Fourcroy born in 1766. Heinz von
  Foerster was born in Vienna, Austria, not Italy.

- The note of “1846Lalanne”, cut off at a LaTeX accent, is completed
  (“described by Tournès, 2000”), and two words run together in it are
  separated; the author of that reference is Dominique Tournès, not
  “Tournés”. “La Méthode Graphique” restored in a media title of
  “1878Marey”.

- Pierre-Simon Laplace died on 5 March 1827, not 5 February. Athanasius
  Kircher was spelled “Kirscher”, in his name, the text of his
  milestone, its slug (now “1646Kircher”) and the key of his reference
  (now `Kircher:1646`).

- Two references cited on the Milestones website but missing from the
  data are added: Hoff & Geddes (1959), “Graphic Recording Before Carl
  Ludwig”, and Mendeleev (1889), “The Periodic Law of the Chemical
  Elements”.

## Version 0.4.2

- New article on the package website, “Exploring Interactivity”
  (<https://friendly.github.io/milestoneR/articles/exploring-interactivity.html>).
  It describes the interactive timeline of the Milestones website
  (<https://www.datavis.ca/milestones/>) and takes a first look at what
  can be done in R instead: an interactive dot plot of milestones by
  subject and aspect, made with `ggiraph`. Hovering over a point shows a
  summary and highlights the same milestone in both panels; clicking it
  shows the full entry from `print_milestone(result = "html")`; the plot
  can be zoomed.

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
