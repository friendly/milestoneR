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

Possible improvements (review, 2026-12-18):

- `expect_in(x, known$...)` still passes when a problem is fixed, so a stale entry goes
  unnoticed. This has already happened: after the data fixes (`data-fixes.md`),
  `known$missing_aid` (1, 45) and `known$no_aspect_mid` (202) in `test-data.R` no longer
  occur in the data, and probably `bad_dates_aid` too, but the tests still pass. Remove
  them, and use `expect_setequal()` (or `expect_length(x, 0)` when the list is empty) so a
  future fix fails the test, as a reminder to remove its entry.
- The entity pattern `&[a-zA-Z]+;` misses numeric entities (`&#233;`); use
  `&(#[0-9]+|[a-zA-Z]+);`. (None in the data now; this just guards against new ones.)

## Problems found while writing the tests (2026-12-08)

Data: the problems in the data, and their fixes, are now in [`data-fixes.md`](data-fixes.md).

YAML export:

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
- [x] An edited volume with no author prints with nothing in front, e.g.
  "(1981). *The Three Voyages ...*. (Ed. Thrower, N. J. W.)"; better to lead with the
  editor, "Thrower, N. J. W. (Ed.) (1981)". Fixed 2026-12-09: it leads with the editor(s),
  "(Ed.)" or "(Eds.)"; test in `test-print.R`.
