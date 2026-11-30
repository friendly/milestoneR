# milestoneR: tasks

Ongoing work on milestoneR. Finished work is recorded in `NEWS.md` and in the dated folders of
`dev/` (see `dev/README.md`). Also summarized in `C:\Dropbox\R\TASKS-all.md`.

Background: the Milestones Project is moving off York's server (datavis.ca). The plan is for the
YAML files in `data-raw/yaml/` to become the editable source of the data, in place of the MySQL
database. Notes on the migration and the discussion with Derek Harnanansingh (who wrote the PHP
app) are in `C:\Dropbox\Documents\datavis.ca-download\` (`Derek-notes.md`,
`milestones-text-format/`).

## Open

### datavis.ca server

- [ ] **Milestones web app returns HTTP 500 on every page** since the server was restored:
  [#1](https://github.com/friendly/milestoneR/issues/1). Probably the old PHP code under PHP 8
  (e.g. ezSQL calls `get_magic_quotes_gpc()`), or the database not restored. Email to UIT,
  cc Derek, drafted 2026-11-30. The same issue covers the incomplete TLS certificate chain.
- [ ] When the app works again: re-check the README links to datavis.ca/milestones, and point
  them at `https://www.datavis.ca/...`.

### Data

- [ ] Rebuild `data/` from the YAML files, which makes them the source of the data
  (`add_date`/`modified_date` become `Date`). A separate step from the 0.4.0 export.
- [ ] `read_milestones_txt()`: read additions/edits in a statquotes-style tagged format. The
  format is sketched in `milestones-text-format/` (see above).
- [ ] A clean `country` (or region) field for each milestone. `vignette("visualizing-milestones")`
  derives one ad hoc from the free-text `location`; 29 milestones have no location.
- [ ] The package data still has the orphan link rows that the YAML export drops (e.g.
  `milestone2subject` has 298 rows for 297 milestones). Fixed when `data/` is rebuilt from YAML.

### Visualization

- [ ] Plotting functions? The plan in `dev/plots/milestone-plots.md` proposed functions for
  four kinds of plot (`dev/mileyears-originals/figs/`). The density plots and the
  subject/aspect dot plot are now in the vignette as code; decide whether any should become
  package functions.
- [ ] Other plots from the originals not yet redone: author lifespans (`lifespan.png`), author
  biography chart (`timespan.png`).

### Release

- [ ] CRAN? Would need the package data size checked, and the `Description` improved.

## Done

- [x] (2026-11-30) R-universe: milestoneR 0.4.1 builds and checks OK on all platforms;
  install line added to the README.
- [x] (2026-11-30) 0.4.1: vignette "Visualizing Milestones" (Figs. 5–6 of Friendly 2005, dot
  plot by subject and aspect); fixed `get_epoch()` for years equal to an epoch's start.
- [x] (2026-11-30) Reorganized `dev/` into dated topic folders, with `dev/README.md`.
- [x] (2026-11-29) 0.4.0: `export_milestones_yaml()`, `read_milestones_yaml()`; `LazyData`
  fix; base-R examples. Added to `friendly/friendly.r-universe.dev` `packages.json`.
