# Tests for milestoneR

Notes on adding a testthat suite. The package had no tests before this. The work is on the
`tests` branch, so that `master` stays as submitted to CRAN (0.4.2); merge it after CRAN
accepts the package. Tracked in `issues/TASKS.md`.

## Running the tests

On the `tests` branch (`git switch tests`):

- `devtools::test()`, or in RStudio *Build → Test Package* (Ctrl+Shift+T): runs all tests.
- `devtools::test(filter = "epochs")`: runs one file, `tests/testthat/test-epochs.R`.
- `devtools::check()` (and `R CMD check`, and CRAN) runs them too.

Setup was `usethis::use_testthat(3)`: `testthat (>= 3.0.0)` in `Suggests`,
`Config/testthat/edition: 3`, and `tests/testthat.R`.

## Status

- 2026-12-08: steps 1–3 done on `tests` (`test-data.R`, `test-epochs.R`, `test-helpers.R`,
  `test-search.R`): 175 pass, 1 skipped (the `get_epoch()` question below).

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

- [ ] `milestone2author` links 16 rows to `aid` 1 (15 milestones) and `aid` 45 (mid 237),
  which are not in `authors()`. Dropped authors, or missing rows?
- [ ] `milestone2subject` and `milestone2aspect` each have a row for mid 297, which is not in
  `milestone()`, with id 0 (the orphan rows already noted in TASKS).
- [ ] Duplicate rows in link tables: `milestone2aspect` mid 58 (Technology) and 201
  (Statistics & Graphics); `milestone2reference` mid 149 (rid 382) and 152 (rid 402);
  `milestone2keyword` mid 107 (crime), 203 (nomogram), 229 (biplot), 273 (table lens).
- [ ] mid 202 has no aspect.
- [ ] HTML entities: 17 text cells (`author` 6, `mediaitem` 9, `milestone` 1, `reference` 1).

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
