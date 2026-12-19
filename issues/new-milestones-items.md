# New milestones items

Coverage in the Milestones database ends ~2000 and is quite thin on the period of the 1990s,
largely because it was hard to tell what later history would consider a milestone. It's time
to open nominations for new items to interested collaborators.

Theme: **"Writing the Modern History of Data Visualization"**

Coverage now (2026-12-18), of 297 milestones: 21 from the 1970s, 16 from the 1980s, 12 from
the 1990s, 5 since 2000 (2002Flanagan tag cloud, 2004Tufte sparkline, 2005Rosling Gapminder,
2006Wickham ggplot2, 2009Krzywinski chord diagram).

## What's in place (2026-12-18; committed in 3f394b2, live on GitHub)

| What | Where |
|---|---|
| Contributor guide: theme, framework, what counts (incl. the 4-year rule), how to nominate, labels, writing it yourself, text and image rules, license | `.github/CONTRIBUTING.md` |
| Nomination form (a GitHub issue form): date, title, who, description, why a milestone, kind, theme, aspect, subject, place, keywords, references, images and links (with source and rights), related milestones, credit, two checkboxes (not a duplicate; consent under CC BY 4.0) | `.github/ISSUE_TEMPLATE/new-milestone.yml` |
| Link to the guide on the "New issue" page | `.github/ISSUE_TEMPLATE/config.yml` |
| Templates for an editor (or a confident contributor) to write an accepted item as YAML | `data-raw/templates/milestone.yaml`, `author.yaml`, `reference.yaml` |
| Data license, CC BY 4.0 (images excluded; package code stays GPL-3) | `data-raw/yaml/LICENSE.md` |
| Credit: `contributors:` (name, affiliation, github, role) and `nomination:` in a milestone file, read by `read_milestones_yaml()` into a `contributor` table; tested | `R/milestones-yaml.R`, `tests/testthat/test-yaml.R` |

**Why `.github/`?** GitHub requires issue forms to be in `.github/ISSUE_TEMPLATE/`.
`CONTRIBUTING.md` could be at the top level instead (GitHub and pkgdown find it in either
place); keeping it in `.github/` keeps it with the form and out of the package build
(`.github` is in `.Rbuildignore`).

`data-raw/templates/` is outside `data-raw/yaml/`, so neither `read_milestones_yaml()` nor
the website build reads it. The templates were tested: filled in, added to a copy of
`data-raw/yaml/`, and read back without problems by `read_milestones_yaml()`.

The form is live: these are on `master` on GitHub.

### Workflow

1. Someone opens a nomination with the form; it gets the label `nomination`.
2. Discussion in the issue; labels `needs-info`, then `accepted`, `declined` or `duplicate`.
3. An editor writes the YAML file from the issue (or the nominator does, by pull request),
   with `status: draft`, `nomination:` pointing at the issue and `contributors:`, then
   checks it with `read_milestones_yaml("data-raw/yaml")`. The pull request says `Closes #n`.
4. When it is ready to show, `status: published`; label `added`. Merging updates the website.

This replaces the old PHP admin pages, with the issue as the record of who proposed what
and why.

### Status

`status` is already in the database, as `draft` or `published`. All 297 milestones are
`published`, and the website should show only those. In the package, nothing filters on `status` yet, so `milestone()` would
include drafts; either filter when the data are rebuilt from the YAML, or merge items only
when they are ready.

### Reviewers

Initially MF only (named in CONTRIBUTING). Reviewers need no special access: the repository
is public, so anyone with a GitHub account can comment on a nomination, and MF sets the
labels. (The limited Triage role exists only for repositories owned by an organization; on a
personal account like this one, a collaborator gets write access.) Add reviewers' names to
"Discussion" in CONTRIBUTING.

## Criteria

From Friendly (2005), "What counts as a milestone?" (source:
`C:\Dropbox\Documents\milestones\euclid\gfkl\whatcounts.tex`). The 2015 chapter (Friendly,
Sigal & Harnanansingh, *Visible Numbers*) describes the framework (record structure, epochs,
aspect and subject) and is cited for that in CONTRIBUTING; it adds nothing on criteria.

- **Kinds of contribution:** true innovations, important precursors, developments or
  extensions.
- **Themes:** (1) graphic forms; (2) graphic content: data collection and recording;
  (3) technology and enablement; (4) theory and practice; (5) theory and data on perception
  of visual displays (plus graphical standards and theories of graphic elements);
  (6) implementation and dissemination.

`CONTRIBUTING.md` restates these and adds, for recent work: a specific contribution by
identifiable people at a known date with a citable source, judged by what it changed, with
evidence of influence (adoption, work that built on it, lasting change in practice); and a
milestone must be **at least 4 years old** (decided 2026-12-18).

## Decided (2026-12-18)

- Minimum age 4 years. Reviewers: MF, with more to be added (see above).
- `status`: use the database's existing `draft` / `published`.
- Credit contributors on the milestone and in a list of contributors.
- Data license CC BY 4.0.

## To do

- [x] **Labels:** `nomination`, `needs-info`, `accepted`, `added`, `declined` (and the
  default `duplicate`) exist in the GitHub repo (checked 2026-12-18). The form and the
  guide are live on `master`.
- [ ] **Contributors page**, once there are contributors: a list generated from the
  `contributor` table (e.g. a pkgdown article, or a page on the Milestones site), with the
  milestones each person contributed to.
- [ ] `DESCRIPTION` says `License: GPL-3` for the whole package, including the datasets.
  After CRAN review, consider saying the data are CC BY 4.0 (e.g. in the README and the
  dataset docs).
- [ ] **A corrections form** too (wrong date, better image, missing reference), or leave
  those to blank issues?
- [ ] **Where to announce:** pkgdown site (pkgdown shows `.github/CONTRIBUTING.md` as a
  page), the Milestones website once it is back, blog, mailing lists, social media.
- [ ] Later, maybe: a Shiny app, or `read_milestones_txt()` (the tagged format) for quick
  entry of many items.
- [ ] **A write-up of this part of the project, after 0.4.2 is on CRAN.** Probably a pkgdown
  article (`vignettes/articles/`, like "Exploring Interactivity") rather than a vignette:
  it is about a process on GitHub that will change, and an article can be updated without a
  CRAN release. Possible outline: the gap (a plot of milestones by decade, from the data);
  what counts (criteria, themes, the 4-year rule); the life of a nomination (issue → labels
  → YAML with `status: draft` → `published`); what a nomination becomes in the data
  (`read_milestones_yaml()`, the `contributor` table); credit and license; how to take
  part. Could also be the announcement (see "Where to announce").

## Review of the form and guide (2026-12-18)

Subject and aspect are in the form (`new-milestone.yml`), both required, single choice,
with the same four values as `aspect()`, `subject()`, `vocabulary.yaml` and the template.
Every milestone has exactly one of each, so single choice is right. Suggestions:

- [x] (2026-12-18, done) **Subject for general methods and software.** In practice nearly all modern items are
  `Mathematical` (1999Wilkinson, 2005Rosling, 2006Wickham), i.e. general, not about one
  kind of data. A nominator of D3 or Shiny might pick `Other`. Add to the subject
  description: "For a general method, or software for any kind of data, choose
  Mathematical."
- [x] (2026-12-18, added) **"Not sure" for aspect and subject**, as for "Kind of contribution". They are
  required, so a nominator who doesn't know must guess; the editor decides anyway.
- [x] (2026-12-18: the template's `note` comment says to record them there if worth keeping) **Kind and theme are not in the data.** The form asks for them, but neither the YAML
  nor the template has a field for them, so they live only in the issue. Fine for review;
  if they should be kept, add a field (or put them in `note`).
- [x] (2026-12-18, reworded without a year) **The 4-year rule** in CONTRIBUTING says "in 2026, work from 2022 or earlier": out of
  date on 2027-01-01. Say "work from at least 4 years before the current year", or update
  it each January.
- [x] (2026-12-18, dropped; the description says to fence BibTeX in backticks) `render: bibtex` on References shows every answer as a code block, so a plain citation
  with a DOI or URL is not clickable. Drop `render`, since plain citations are allowed.
- [x] (2026-12-18: a GitHub search link and the `search_*()` functions) CONTRIBUTING step 1 (check it isn't there) points only to the file names. Also point to
  the pkgdown reference pages or `search_milestones()` / `search_authors()`.
- [ ] CONTRIBUTING cites the 2015 chapter at `https://www.datavis.ca/papers/MilestonesProject.pdf`,
  which is offline for now. Not
  checked by CRAN (`.github` is build-ignored), but readers will hit it now.
- [x] (2026-12-18, fixed in `data-raw/fix-data.R`, section 6) Data, aside: 1974USCensus,
  1975Census and 1973USBudget have subject `Mathematical`; `Human` looks more apt (cf.
  1976USCensus).

## Candidates to seed the call (unchecked)

Ideas to check, not yet researched: dates and attributions are from memory and need
sources. Some may be better as additions to existing items.

- Dynamic queries and starfield displays (Ahlberg & Shneiderman, early 1990s) → Spotfire
- Trellis displays (Becker, Cleveland & Shyu, 1990s); cf. 1987Becker, 1975Cleveland
- Graphical perception experiments (Cleveland & McGill, 1984): not in the collection
  (perception items are 1926Eells, 1927Huhn, 1974Wainer, 1975Chernoff)
- R (Ihaka & Gentleman, 1990s), as the platform for much later graphics software
- Polaris / Tableau (Stolte, Tang & Hanrahan, early 2000s), visual query languages
- Many Eyes (Viégas & Wattenberg, 2007), social data visualization
- Protovis (2009) and D3 (Bostock, Ogievetsky & Heer, 2011), web graphics
- Shiny (2012), interactive statistical applications on the web
- Vega-Lite (Satyanarayan et al., 2017), a grammar of interactive graphics
- t-SNE (van der Maaten & Hinton, 2008) and UMAP (2018): visual maps of high-dimensional data
- Warming stripes (Ed Hawkins, 2018)
- COVID-19 dashboards and "flatten the curve" graphics (2020)
- Visualization in data journalism (e.g. *The New York Times* graphics desk)
