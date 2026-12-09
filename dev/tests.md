# Tests for milestoneR

Notes on adding a testthat suite. The package had no tests before this. The work was done on
the `tests` branch and merged into `master` on 2026-12-09, in the development version
0.4.2.9000 (0.4.2 as submitted to CRAN is tagged `v0.4.2`). Tracked in `issues/TASKS.md`.

## Running the tests

- `devtools::test()`, or in RStudio *Build → Test Package* (Ctrl+Shift+T): runs all tests.
- `devtools::test(filter = "epochs")`: runs one file, `tests/testthat/test-epochs.R`.
- `devtools::check()` (and `R CMD check`, and CRAN) runs them too.

Setup was `usethis::use_testthat(3)`: `testthat (>= 3.0.0)` in `Suggests`,
`Config/testthat/edition: 3`, and `tests/testthat.R`.

## Status

- 2026-12-08: steps 1–3 done on `tests` (`test-data.R`, `test-epochs.R`, `test-helpers.R`,
  `test-search.R`): 175 pass, 1 skipped (the `get_epoch()` question below).
- 2026-12-09: steps 4–5 done (`test-yaml.R`, `test-print.R`, snapshots in
  `tests/testthat/_snaps/print.md`), plus an author-dates check in `test-data.R`. 6 files,
  317 expectations pass, 1 skipped; `R CMD check` 0 errors, 0 warnings, 0 notes.

Notes on steps 4–5:

- `test-yaml.R` also checks that a second export writes the same files (the YAML is meant
  to be under version control), and that `data-raw/yaml/` agrees with the package data. That
  last test runs only in the source tree (`devtools::test()`), because `data-raw/` isn't in
  the built package.
- Snapshot tests are skipped on CRAN. After a deliberate change to printed output, review and
  accept it with `testthat::snapshot_review("print")` / `snapshot_accept("print")`. The
  snapshots use the default epochs, not `extend = TRUE`, whose last epoch ends at the
  current year.

## Plan, in order

1. **Data integrity** (`test-data.R`). The 12 tables have the expected columns and row
   counts; ids are unique; every id in a `milestone2*` table exists in `milestone()` and in
   the table it links to; no HTML entities in text. Comes first because rebuilding `data/`
   from the YAML files must not change the data by accident.
2. **Epochs** (`test-epochs.R`). `define_epochs()` (default, `extend`, custom, errors),
   `get_epoch()` at and between boundaries, outside the range, `NA`, `label = FALSE`;
   `epoch_boundaries()`. A bug has shipped here before (`get_epoch()`, fixed in 0.4.1).
3. **Lookup and search** (`test-helpers.R`, `test-search.R`). `get_milestone_*()` for a known
   milestone (Halley, mid 53), one with no media, a mid that doesn't exist, a vector of mids;
   `search_*()` with a known hit, no hits, each `fields` and `output`.
4. **YAML round trip** (`test-yaml.R`), from `dev/check-yaml-roundtrip.R`: export to a temp
   directory, read back, all 12 tables reproduced.
5. **Printing** (`test-print.R`). Each `result` format runs and contains the key text; a few
   snapshot tests (`expect_snapshot()`).

Known data problems are listed in the tests, so the tests pass now but fail on any *new*
problem; remove each entry when its problem is fixed.

## Problems found while writing the tests (2026-12-08)

Data (see also `issues/TASKS.md`, Data):

- [x] `milestone2author` links 16 rows to `aid` 1 (15 milestones) and `aid` 45 (mid 237),
  which are not in `authors()`. Dropped authors, or missing rows? Mostly fixed
  (`data-raw/fix-data.R`, section 6, 2026-12-09): `aid` 1 was "Unknown"; links dropped for
  11 milestones whose author is unknown (incl. 335BCPeutinger); 1933Neurath and
  1798Senefelder relinked to their authors; 1975Census relinked from 45 to 286 (U.S.
  Bureau of the Census); 1857ISI and 1857aISI linked to a new author, the International
  Statistical Congress (`aid` 354).
- [x] `milestone2subject` and `milestone2aspect` each have a row for mid 297, which is not in
  `milestone()`, with id 0 (the orphan rows already noted in TASKS). mid 297 is an empty
  draft in the database; rows dropped (`data-raw/fix-data.R`, 2026-12-09, branch
  `data-fixes`).
- [x] Duplicate rows in link tables: `milestone2aspect` mid 58 (Technology) and 201
  (Statistics & Graphics); `milestone2reference` mid 149 (rid 382) and 152 (rid 402);
  `milestone2keyword` mid 107 (crime), 203 (nomogram), 229 (biplot), 273 (table lens).
  Dropped (`data-raw/fix-data.R`, 2026-12-09).
- [x] mid 202 has no aspect. Now Statistics & Graphics (section 6, 2026-12-09).
- [x] HTML entities: 17 text cells (`author` 6, `mediaitem` 9, `milestone` 1, `reference` 1).
  Decoded (`data-raw/fix-data.R`, 2026-12-09); e.g. `lname` "Lumi&egrave;re" is now
  "Lumière", so it prints correctly in every format.
- [x] (2026-12-09) 24 authors have a `birthdate` or `deathdate` whose year disagrees with
  `lived`, e.g. Abbott (aid 2): lived 1838–1926, deathdate 2010-12-26; Bertin (aid 34):
  1918–2010, deathdate 2005-03-10. Most of the wrong dates are 2002–2012, so they look like
  the dates the records were edited. `print_author()` shows them. The aids are listed in
  `test-data.R` (`known$bad_dates_aid`). Fixed (`data-raw/fix-data.R`, section 4,
  2026-12-09): 20 were real dates with their parts scrambled when stored (stored day = real
  two-digit year, stored year = real month, stored month = real day); 4 had a wrong digit or
  a wrong `lived`. Checked against sources where the day was in doubt (Kruskal, Cheysson).
  Also noticed: aid 131 is spelled "Harmon"; it should be Harry H. Harman. Fixed in the
  author and media title (section 5); the slug of mid 214 is still `1944Harmon` (a key, so
  left as it is for now). Slug changed to `1944Harman` too (2026-12-09).
- [x] (2026-12-09) Abbott's *Flatland* (rid 365) was a reference of 1701Halley,
  1798Senefelder and 1960sFisher, as well as 1884Abbott. Links dropped (section 6).
  Cause, from the PHP admin code (`admin/includes/milestones.php`,
  `xhr/db_milestone_edit.php`): on a milestone's edit page each existing reference is a
  drop-down list of the references of its type, sorted by author, which leaves out
  references with an empty author and has no blank "Choose..." entry. A reference with no
  author (6 books, all edited volumes) is not in its own list, so the browser shows the
  first entry (for books, *Flatland*), and saving (which deletes and re-inserts all of a
  milestone's references) replaces it. Adding a reference was safe ("Choose..." first).
  Only books were affected: the first article (Anderson 1928) and chapter (Barnard 1969)
  are cited only by their own milestones. The lost references are no-author books that no
  milestone cites; restored (section 6): `Thrower:1981` (*The Three Voyages of Edmond
  Halley*) for 1701Halley and `Tomlinson:1988` (*Reflections on a Revolution ...
  1958-1988*) for 1960sFisher. For 1798Senefelder the third such book, `Pearson:1978`,
  doesn't fit, so `Senefelder:1819` (*A Complete Course of Lithography*), also cited by no
  milestone and mentioned in its description, is added instead.
  Lesson for a new admin interface: drop-down lists need a blank entry, and must include
  every reference.
- [ ] 37 references are cited by no milestone (including `Pearson:1978`, Quetelet 1831,
  Dupin 1827, Stigler 1986, and a junk "Test, A (2008)", rid 591). Some may be lost
  links. Unresolved.
- [ ] Printing: an edited volume with no author prints with nothing in front, e.g.
  "(1981). *The Three Voyages ...*. (Ed. Thrower, N. J. W.)"; better to lead with the
  editor, "Thrower, N. J. W. (Ed.) (1981)".
- [x] (2026-12-09) Duplicate reference: rid 579 repeated rid 577 (d'Ocagne 1885), with the
  same BibTeX key `Ocagne:1885`, and no milestone cited it. Dropped (section 7).
- [x] `export_milestones_yaml(overwrite = TRUE)` leaves the files of milestones that no
  longer exist (or whose slug changed) in `milestones/`; `1944Harmon.yaml` had to be
  removed by hand. It should remove stale files, or warn about them. Fixed 2026-12-09: it
  removes them, and says so; test in `test-yaml.R`.

Epochs:

- [ ] `get_epoch()` returns `NA` for the last epoch's end year: 2000 with the default epochs,
  and the current year (2026) with `extend = TRUE`, so a 2026 milestone has no epoch. Epochs
  are `[start, end)`; should the last one include its end?
- [ ] `define_epochs(breaks = ..., labels = ...)` without `style = "custom"` silently ignores
  `breaks` and `labels` and returns the default epochs. Warn, or set `style = "custom"`
  when `breaks` is given?
- [ ] `get_epoch("x", e)` gives `NA` with a coercion warning; an error might be clearer.

Lookup and search:

- [ ] For a mid with nothing linked, `get_milestone_authors()`, `_references()` and
  `_media()` return `data.frame()` (no columns), but `_keywords()`, `_subjects()` and
  `_aspects()` return a 0-row table with the usual columns. Better the same for all: the
  0-row table, so code that uses the columns still works.

Printing (2026-12-09; the snapshots record the current output, so a fix means accepting new
snapshots):

- [x] `result = "md"`: the Keywords, Subjects and Aspects lines are separated by single
  newlines, so in rendered markdown they run together as one paragraph. Needs a blank line
  between them, or a list. Fixed on `tests` (2026-12-09): a blank line between them.
- [x] `result = "html"`: text isn't HTML-escaped, e.g. `Statistics & Graphics` is written
  with a bare `&`. A title or description containing `<` would break the markup. Fixed on
  `tests` (2026-12-09): `.html_escape()` escapes `<`, `>` and a bare `&` in the HTML of
  `print_milestone()`, `print_author()` and `print_reference()`, keeping the entities still
  in the data (e.g. `Lumi&egrave;re`), and `"` in `href`.
- [x] References print differently in the cli format and the others. For Halley 1701 (rid
  290), cli shows the publisher and address ("London: Author") but text, md and html don't;
  text quotes a book title ("Flatland: ...") but cli doesn't. Fixed on `tests`
  (2026-12-09): all four formats use one function, `.format_reference_with()`, and differ
  only in markup. Book titles are now in italics everywhere (`_..._` in plain text); address
  and publisher show for any type that has them (about 70 references changed beyond the title
  style, mostly by adding the place of publication of old works typed as articles); no doubled period after
  "John, V." or "n.p."; cli gives `46(4)`, not `46. (4)`.
