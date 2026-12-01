## Test environments

* local Windows 11 x64, R 4.6.2 (2026-10-29 ucrt)
* win-builder (R-devel, 2026-11-17 r90926 ucrt)

## R CMD check results

0 errors | 0 warnings | 1 NOTE (win-builder only; local check: 0 notes)

* This is a new submission.

* Possibly misspelled words in DESCRIPTION: 'Sigal', 'Harnanansingh'. These are the names
  of the co-authors of the cited paper (Friendly, Sigal and Harnanansingh, 2015), and are
  spelled correctly.


## Reverse dependencies

None (new package).

## Comments

milestoneR provides the database of the Milestones Project, a collection of nearly 300
events in the history of thematic cartography, statistical graphics and data
visualization, with functions to search, print and classify them.

The project's website, <https://www.datavis.ca/milestones/>, was down for a time after a
server move. It is back online, and its URLs in the package pass the URL check (also with
R's curl using OpenSSL).

## Recent changes (from NEWS.md)

### Version 0.4.2

* New vignette, "How To: Find Historical Graphs for Your Writing"
  (`vignette("finding-graphs")`): finding milestones by person, kind of graph, topic,
  period or place; images and links; references and BibTeX for citation.
* "Visualizing Milestones" has a new section: a dot plot of milestones over time by subject
  and by aspect, with the epochs labeled.
* New article on the package website only, "Exploring Interactivity": an interactive dot plot
  made with `ggiraph`. It is not a vignette because, as a self-contained HTML file, it is
  too large (over 9 MB) for CRAN; its packages are in `Config/Needs/website`, not `Suggests`.
* README: install from R-universe, a list of the vignettes, and updated references with DOIs.

### Version 0.4.1

* New vignette, "Visualizing Milestones" (`vignette("visualizing-milestones")`), reproducing
  Figs. 5 and 6 of Friendly (2005): density plots of milestone dates with the epochs marked,
  and a comparison of Europe with North America.
* Fixed: `get_epoch()` returned `NA` for a year equal to the start of the last epoch (e.g.
  1975), dropping 7 milestones from any count by epoch. Epochs are now documented as
  `[start, end)`, and the code is vectorized.
