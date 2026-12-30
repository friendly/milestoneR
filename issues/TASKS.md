# milestoneR: tasks

Ongoing work on milestoneR. Finished work is recorded in `NEWS.md` and in the dated folders of
`dev/` (see `dev/README.md`). Also summarized in `C:\Dropbox\R\TASKS-all.md`.

The plan is for the YAML files in `data-raw/yaml/` to become the editable source of the data, in
place of the original MySQL database.

Tasks that a helper or RA could take on (images, sources and rights, data checks) are
described in [`help-wanted.md`](help-wanted.md).

Things for MF to check and decide (references, text, links, missing information), found
while cleaning the data: [`MF-check.md`](MF-check.md).

## Open

### Website links and timeline

- [ ] **datavis.ca links.** The website is being moved and is offline for now, so links to it in
  the package fail. Recheck with `urlchecker::url_check()` (and `CURL_SSL_BACKEND=openssl`)
  before CRAN looks at 0.4.2. If they still fail, what would need to change:
  - `cran-comments.md`: says the site is back and its URLs pass the URL check.
  - About 20 links: `README.Rmd`/`README.md`, `NEWS.md`, the vignettes, and the `@source`
    docs in `R/aspect.R`, `author.R`, `keyword.R`, `mediaitem.R`, `milestone.R`,
    `reference.R`, `subject.R` (`man/*.Rd`). Make them plain text, not links.
  - `vignette("finding-graphs")` shows the Nightingale coxcomb image from datavis.ca
    (chunk `media-show`): drop it or use another source.
  - Data: `mediaitem()$url` and the YAML `file:`/`url:` values, and so the links that
    `print_milestone()` prints. Not a CRAN issue, but they need the same paths to be served.
- [ ] Interactive timeline to replace SIMILE: prototype on the `timeline` branch
  (`view_timeline()`), parked for now. Notes,
  and what to settle before merging: `dev/interactive-timeline.md` (also on `master`).

### Data

- [ ] Rebuild `data/` from the YAML files, which makes them the source of the data
  (`add_date`/`modified_date` become `Date`). A separate step from the 0.4.0 export.
- [ ] `read_milestones_txt()`: read additions/edits in a statquotes-style tagged format. The
  format is sketched in `milestones-text-format/`.
- [ ] A clean `country` (or region) field for each milestone. `vignette("visualizing-milestones")`
  derives one ad hoc from the free-text `location`; 29 milestones have no location.
- [ ] Leftover HTML entities in the data, e.g. `authors()` has the Lumière brothers as
  `Lumi&egrave;re`. Check all text fields for `&[a-z]+;`.
- [ ] Wrong links? Halley's 1701 contour map (mid 53) lists Abbott's *Flatland* (1884) among
  its references.
- [ ] The package data still has the orphan link rows that the YAML export drops (e.g.
  `milestone2subject` has 298 rows for 297 milestones). Fixed when `data/` is rebuilt from YAML.

### Visualization

- [x] Plotting functions (0.4.2.9200): `plot_milestone()` with six types, `geom_epochs()`,
  `milestone_dates()`, `milestone_density()`, `milestone_region()`; class `milestones` with
  `print()`, `summary()`, `plot()`. Design: `dev/plots/plot-milestone-design.md`. When these
  are essentially done, revise the vignettes to use them (MF, 2026-12-22).
- [ ] "Visualizing History: Details Matter": **draft** (2026-12-22) as a pkgdown article,
  `vignettes/articles/details-matter.Rmd`, from the displays and method choices in
  `dev/subject-aspect-density.md`. To do:
  - MF to check the account of Rosenberg & Grafton (2010), *Cartographies of Time*
    (written from general knowledge, not with the book in hand), and the historical
    readings (moral statistics about 1835; thematic mapping about 1835).
  - "What the history shows" and "Lessons": in MF's words.
  - When settled, make it a regular vignette (`vignettes/`), with figure sizes kept
    down for CRAN.
- [x] Author plots (2026-12-22): `author_dates()` and `plot_author()`, types "lifespans"
  (chart of biography, packed rows), "distribution" (age at death) and "age" (age at
  milestones). Data problems found: `issues/MF-check.md`, "Authors".
- [ ] Selecting milestones and authors by attribute (subject, aspect, epoch, place, author),
  across the link tables: design notes and decisions for MF in `dev/filter-design.md`.
- [ ] `plot_author()` to do: interactive lifespans (hover for name, dates and milestones);
  a person/organization field in the author table (now guessed from the name); add a
  section on authors to the Details Matter article?

### Interactivity

The interactive timeline at <https://www.datavis.ca/milestones/> let you scroll horizontally
through time and the epochs, and hover over or click an item for its details. Replicating it is too much work for now. An R htmlwidget can give a
limited version that works in a pkgdown article or the RStudio viewer, with no server needed. Put
the widget packages in `Suggests`, and use them only if they're installed.

- [x] **Step 1: interactive dot plot.** `plot_milestone(type = "dots", interactive = TRUE)`
  (ggiraph): tooltips with date, tag, authors and location; a click shows the full entry
  from `print_milestone(result = "html")` in a box under the plot. Started as the article
  `exploring-interactivity` (`vignettes/articles/R/interactive-dotplot.R`), which still has
  its own code, with both panels (subject and aspect) and epoch tooltips; revise it to use
  the function along with the vignettes.
- [ ] **Step 2: scrollable timeline.** The closest match to the old site is
  [timevis](https://daattali.com/shiny/timevis-demo/) (vis.js Timeline):
  - The display scrolls and zooms horizontally through time.
  - `groups` would give one lane per aspect or subject.
  - `type = "background"` items would shade the epochs.
  - Each item's `title` (its tooltip) can hold the HTML from `print_milestone()`.
  - Limits: use milestones from 1500 on, since very early and BC dates are awkward in JavaScript
    `Date`. Showing images (`mediaitem`) in the details would need the image URLs to work, i.e.
    after the migration.
- [ ] If either works well, wrap it as a package function, e.g. `milestone_timeline(group = "aspect")`.
- [ ] The article "Exploring Interactivity" (`vignettes/articles/`, 2026-11-30) has the first version of step 1. Still to
  do: describe how the epochs are shown (shaded bands, with tooltips giving each epoch's
  description).

### Tests

- [x] (2026-12-09) testthat suite (data, epochs, lookup and search, YAML round trip,
  printing) merged into `master` in 0.4.2.9000, with fixes to md, html and reference
  printing. Plan, how to run them, and the problems found so far: `dev/tests.md`.
- [ ] Data pass: fix the data problems the tests found (`dev/data-fixes.md`), on a separate
  branch; update the `known` lists and row counts in `test-data.R` as each is fixed.

### Release

- [x] (2026-11-30) **Submitted 0.4.2 to CRAN (first submission)**, confirmed by email.
  `CRAN-SUBMISSION` records commit `d1cb3c6`. Awaiting CRAN review: keep `master` to
  planning documents until then, so any fix CRAN asks for starts from the submitted code.
  Final checks: local `R CMD check --as-cran` 0/0/0; win-builder (R-devel) 1 NOTE (new
  submission; the names 'Sigal', 'Harnanansingh').
- [x] (2026-12-09) Changed plan: development continues on `master` as 0.4.2.9000, with
  small, tested changes, instead of waiting for the CRAN review. The submitted code is tagged
  `v0.4.2` (commit `d1cb3c6`, checked against the tarball in CRAN `incoming/newbies/`). If
  CRAN asks for changes, resubmit as a new version (0.4.3), made from `v0.4.2` or from
  `master`, depending on what has changed by then. Before any submission: win-builder and
  R-hub (no GitHub Actions for now).
- [x] (2026-12-01) CRAN incoming pretest passed: Windows and Debian, each 1 NOTE (the same
  as above). Now waiting for CRAN's manual checks for new submissions.
  <https://win-builder.r-project.org/incoming_pretest/milestoneR_0.4.2_20261201_032024/>
- [ ] (2026-12-08) Still in CRAN's `newbies/` queue: 411th of 616 by upload time (the
  oldest there is from 2026-11-15). ggsprings 0.5.0 is 358th. Neither has reached
  `inspect/`, `pending/` or `publish/` yet.

  Workflow used: the standard `myutil` release checks
  (`C:\R\Projects\myutil\R\release_checks.R`, `?release_checks`; workflow in
  `C:\Dropbox\R\TASKS-all.md`, "Workflow: CRAN submissions"). Run them from the milestoneR
  root: `release_preflight()`, `release_document()`, `release_spelling()`,
  `release_urls()`, `release_site()`, `release_build()`, `release_check()`, then
  `release_check_win()`. Then `release_cran_comments()`. Or run them all with
  `release_run_all(full = TRUE)`. No reverse dependencies, so `release_revdep()` isn't needed.
  
  Things to fix first, specific to this package:
  - [x] (2026-11-30) **`Description`** rewritten: "Provides access to ...", software names in
    single quotes, the reference cited by URL (friendly.github.io), no datavis.ca URL.
    
  - [x] (2026-11-30) **URLs to datavis.ca.** Checked with `urlchecker` and R's curl switched
    to OpenSSL (`CURL_SSL_BACKEND=openssl`), as on CRAN's Linux machines. With OpenSSL,
    *every* datavis.ca URL failed (about 20 of them) because of the incomplete certificate
    chain. On Windows, where R's curl uses Schannel, they passed, so a local check alone
    wouldn't have caught this.
    
    - Changed: papers now link to `https://friendly.github.io/papers/...`. The data docs'
      `@source` gives `https://www.datavis.ca/milestones/` as plain text, plus a link to
      the Milestones Project paper. The "Lifecycle" badge link now points to
      lifecycle.r-lib.org, since the old one redirected. The check now passes with OpenSSL.
      
  - [x] (2026-11-30) **Links restored.** The website was fixed; the plain-text URLs below are links again, and all pass with
    `CURL_SSL_BACKEND=openssl`. The `FLAG` comments in `README.Rmd` are removed.
    - `README.Rmd`: the Milestones website and calendar (paragraph after the logo), and the
      list of the site's features (period pages `?group=1700s`, `?group=1850%2B`,
      `?group=1900%2B`, `?page=keyword+index`, `?page=related`, `?query=Playfair`).
      Marked with `<!-- FLAG ... -->` comments, which list the URLs.
    - `R/aspect.R`, `author.R`, `keyword.R`, `mediaitem.R`, `milestone.R`, `reference.R`,
      `subject.R`: `@source` (`https://www.datavis.ca/milestones/` as code).
    - `vignettes/articles/exploring-interactivity.Rmd` and `vignettes/finding-graphs.Rmd`: the website address
      as code.
    - `NEWS.md` 0.4.2: the website address as code.
    
  - [x] (2026-11-30) Spelling: `inst/WORDLIST` created (68 words). Also fixed a typo and the
    wrong subtitle of *Visible Numbers* in `?define_epochs`, "freeform" → "free-form", and
    British → US spelling (colour, grey, labelled) in vignette text, to match
    `Language: en-US`. `spelling::spell_check_package()`: no errors.
    
  - [x] (2026-11-30) Vignette size: built as a self-contained CRAN vignette, "Exploring
    Interactivity" was 9.3 MB (the ggiraph JavaScript plus the embedded entries), making the
    tarball 5.7 MB. Moved to a pkgdown-only article, `vignettes/articles/` (in
    `.Rbuildignore`); its packages moved from `Suggests` to `Config/Needs/website`. Tarball
    now 506 KB. `finding-graphs` still shows one image straight from datavis.ca; fine on
    CRAN, but it depends on the server.
    
  - [x] (2026-11-30) win-builder (R-devel): 1 NOTE. New submission; 'Sigal',
    'Harnanansingh' flagged as misspelled (names); the Harvard UP book URL returned 202, so
    it was replaced by the book's DOI (and the title corrected to "*A* History of ...").
    
  - [x] (2026-11-30) `cran-comments.md` written (by hand; `release_cran_comments()` pastes the
    whole NEWS.md for a package not yet on CRAN).
    
  - [x] (2026-11-30) `devtools` dropped from `Suggests`: the "Getting Started" vignette no
    longer calls `devtools::load_all()`. Nothing shipped in the package should use it.

  - [X] Ask Matt Dubins (co-author, `aut`) that he's OK with the submission.
- [ ] **After acceptance:**
  - [ ] GitHub release with `usethis::use_github_release()` (reads, then deletes,
    `CRAN-SUBMISSION`).
  - [ ] Bluesky post, as in the CRAN workflow in TASKS-all.md.
  - [ ] README install section: `install.packages("milestoneR")`, with R-universe for the
    development version; add a CRAN badge.

## Done

- [x] (2026-11-30) R-universe: milestoneR 0.4.1 builds and checks OK on all platforms;
  install line added to the README.
- [x] (2026-11-30) 0.4.1: vignette "Visualizing Milestones" (Figs. 5–6 of Friendly 2005, dot
  plot by subject and aspect); fixed `get_epoch()` for years equal to an epoch's start.
- [x] (2026-11-30) Reorganized `dev/` into dated topic folders, with `dev/README.md`.
- [x] (2026-11-29) 0.4.0: `export_milestones_yaml()`, `read_milestones_yaml()`; `LazyData`
  fix; base-R examples. Added to `friendly/friendly.r-universe.dev` `packages.json`.
  
## New ideas

### Framing: an R companion to the Milestones Project

- [ ] (2026-12-19) Present the site as "An R Companion to Milestones in the History of Data
  Visualization ...", to promote it and to call for wider participation. The idea, and what
  to decide: [`framing-companion.md`](framing-companion.md).

### Milestones image database

- [ ] Survey work done last year to take the images & descriptions from the old IMatch database and make it accessible here
  - [x] (2026-11-30) Find the old work and flesh out what has been done
    C:\Dropbox\Documents\milestones\iMatch-export
    C:\Dropbox\Documents\milestones\IMatch Databases v3.6
    
  - [x] (2026-11-30) Create a separate `issues/milestones-image-db.md` file to plan for this &
    track it. Survey: IMatch records link to 168 of the 297 milestones, but to only 9 of the
    81 with no image.
  - [ ] Determine if some images in milestoneR could be replaced by higher-res ones (phase 1
    of the plan in `issues/milestones-image-db.md`)

### New milestones items & images
- [ ] How to add a milestones item, or images? This would largely replace the old database admin pages
  - Base the additions on `.yaml` or tagged `.txt` files (Is there a better name for these, with available tools?)
    The tagged format is essentially R's DCF format (as in `DESCRIPTION` files), read by
    `read.dcf()` with no extra package.
  - Initially used only by a milestoneR admin
  - Would like to extend coverage to recent work >2000. But this could open a can of worms-- what is milestones noteworthy?
- [ ] (2026-12-20) **Editing facility** to replace the old admin pages: `milestone_record()` in
  the package (a one-screen view of a record), and a local Shiny admin app in its own
  repository that edits the YAML files. Design: [`admin-editing.md`](admin-editing.md).
  - [x] (2026-12-20) `milestone_record()`, on branch `milestone-record`.
  - [ ] The admin app.
- [ ] (2026-12-28) **Candidate: Pen's Parade (1971).** Jan Pen, *Income Distribution* (Allen
  Lane, 1971), Fig. 1 "A parade", p. 59: incomes shown as people's heights, in a parade lasting
  one hour, ordered from poorest to richest. Not in the database yet. Raised by Paul Kahn's "Case 1" in the
  Infographia Hungarica thread (`C:\Dropbox\Documents\InfographiaHungarica\`).
  - Images: Fig. 1 (Internet Archive copy, borrow only), and the hardcover dust jacket by
    Martin Bassett (five columns of stretched and squashed figures).
  - Related, possibly for links or the "Evolution of a graphical idea" item below: Neurath,
    *Modern Man in the Making* (1939), "Profile of Family Income in Columbia, SC, 1933"
    (Isotype; see `1924Neurath`, `1933Neurath`); the 1913 NYC "Parade of graphics"
    (`1913City`); Wittenberg's South Africa 1993 video; S. J. Rey (2025) "pengrams" in
    *REGION*; G. Wezerek, "This Is American Income Inequality", NYT, 2026-12-27.
  - Check the date and the details against the book before adding it. As the database stands,
    a 1971 entry is recent.
  
### Evolution of a graphical idea 
  - A logical extension of the `finding-graphs.Rmd` vignette

### Shiny apps

- [ ] Basic: put in search terms, display the results using the tools mentioned in `finding-graphs.Rmd`

### ggplot tools & helpers
= [ ] Do one of the milestones plots in ggplot2, and see if there are any helper functions for this that would be useful in the package

