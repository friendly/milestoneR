# Selecting milestones and authors: design notes

Status: **notes only, not implemented** (2026-12-22). Prompted by the authors section of the
"Details Matter" article, where each figure needed a few lines of base R to choose its
authors.

## The problem

The plots take a subset: `plot_milestone(x = )` takes milestones or milestone ids, and
`plot_author(x = )` takes authors or author ids. But most useful subsets depend on the
link tables, so they need joins:

| Question | Needs |
|---|---|
| Milestones in cartography, 1750-1900 | `milestone2aspect` + dates |
| Milestones by Playfair or Minard | `milestone2author` + `authors()` |
| Authors of milestones in cartography | `milestone2aspect` + `milestone2author` |
| Authors whose first milestone was in the Golden Age | `milestone2author` + dates (now in `author_dates()$first`) |
| Authors born in France who lived into the 1800s | `authors()` (birthplace is free text) |
| Milestones with the keyword "contour" and an image | `milestone2keyword` + `mediaitem` |

In the article this was done twice, each time differently:

```r
au <- author_dates()
golden <- au[!is.na(au$first) & au$first >= 1850 & au$first < 1900, ]

carto <- author_dates(by = "aspect")
carto <- carto[carto$group == "Cartography", ]   # main aspect only, not "any"
```

The second one quietly uses an author's *main* aspect (the most common one among the
author's milestones), which may not be what was meant. A selection tool should make that
kind of choice explicit.

What already exists:

* `search_milestones()`, `search_keywords()` and `search_authors()`: a regular expression
  over text fields, giving milestone ids (or data, or printed entries).
* `get_milestone_authors()`, `get_milestone_subjects()`, ... : from one milestone to its
  linked rows.
* `milestone_dates(by = )` and `author_dates(by = )`: grouping, with named lists of ids for
  groups of your own.
* `milestone()` returns class `milestones` (a tibble), which survives `[` and `subset()`.

What is missing is selection **by attribute across the link tables**, and a way to go
**from a set of milestones to their authors and back**.

## Options

### A. Vectorized predicates (no new dependency)

Functions of an id vector that return `TRUE`/`FALSE`, usable in `[`, `subset()` and
`dplyr::filter()` alike:

```r
ms <- milestone()
subset(ms, in_aspect(mid, "Cartography") & date_from_numeric >= 1750)
dplyr::filter(ms, in_subject(mid, "Human"), by_author(mid, "Playfair|Minard"))

au <- authors()
subset(au, authored(aid, aspect = "Cartography"))      # any of their milestones
```

Candidates: `in_subject(mid, ...)`, `in_aspect(mid, ...)`, `in_epoch(year, ...)`,
`in_region(mid, ...)`, `has_keyword(mid, pattern)`, `has_image(mid)`,
`by_author(mid, pattern)`; for authors, `authored(aid, mid = , subject = , aspect = )`,
`born_in(aid, country)`, `alive_in(aid, from, to)`.

* For: small, composable, and they work with base R and dplyr (and data.table) with no
  methods to register. Easy to test.
* Against: many small exported names; a user must know the column to pass (`mid`, `aid`).
  Names like `in_subject` may clash with other packages.

### B. One function per table, with named criteria

```r
select_milestones(from = 1750, to = 1900, aspect = "Cartography")
select_milestones(author = "Playfair|Minard")
select_authors(aspect = "Cartography", first = c(1850, 1899))
select_authors(milestones = select_milestones(epoch = "Golden Age"))
```

Criteria are combined with AND; several values in one criterion with OR. Results:
`select_milestones()` gives a `milestones` data frame (or ids, with `output = "mid"`, as
in `search_milestones()`); `select_authors()` gives author rows (or ids), ready for
`author_dates()` and `plot_author()`.

* For: discoverable (one help page lists every criterion), reads well, handles the joins
  and the choices (any vs main aspect; `date_from` vs `date_to`; missing values) in one
  place, with documented defaults.
* Against: a fixed set of criteria; anything else needs base R anyway. Two more functions
  next to the three `search_*()`.

### C. dplyr methods

`filter()` methods for the `milestones` class, with helper verbs (`filter(ms, subject ==
"Human")` made to work by joining on the fly, or `join_subjects(ms)` to add the columns
first).

* For: natural to tidyverse users.
* Against: dplyr becomes at least a Suggests with S3 methods registered conditionally; the
  "virtual columns" are magic and hard to document. Users who want this can already join
  the link tables themselves. **Not recommended**, at least not first.

### Bridges between milestones and authors (needed with A or B)

```r
milestone_authors(ms)   # authors of a set of milestones (ids or data frame) -> author rows
author_milestones(au)   # milestones of a set of authors -> milestones
```

These make the two kinds of subset interchangeable: "the authors of the Golden Age
milestones" is `milestone_authors(select_milestones(epoch = "Golden Age"))`.

## Recommendation

**B on top of A**, with the bridges: the predicates (A) as the building blocks, tested on
their own, perhaps exported later; `select_milestones()` and `select_authors()` (B) as the
documented interface, built from them. Skip C.

The article's examples would become:

```r
golden <- select_authors(first = c(1850, 1899))
carto  <- select_authors(aspect = "Cartography")              # any milestone in it
carto1 <- select_authors(aspect = "Cartography", main = TRUE) # as now
```

## Decisions for MF

1. **Names.** `select_*()` echoes `dplyr::select()` (which picks columns, not rows), and
   `filter_*()` echoes `dplyr::filter()` and `stats::filter()`. Alternatives:
   `pick_milestones()`, `milestones_where()`, `find_milestones()`, or extending
   `search_milestones()` with criteria beside `pattern` (one function for text and for
   attributes).
2. **Authors by subject or aspect:** "any of their milestones" (default?) or the "main"
   one, as `author_dates(by = )` does now; or both, with an argument.
3. **Milestone dates:** select on `date_from` only, or count a milestone dated "1820-1830"
   as in a range it overlaps?
4. **Text matching:** regular expressions, case-insensitive, as in `search_*()`
   (`author = "Playfair"`); exact values for controlled vocabularies (`subject`, `aspect`,
   `epoch`), with an error that lists the valid values.
5. **Missing values:** a milestone with no location is not in any region; an author with no
   birthplace is not in any country. Leave them out silently, or report how many, as
   `plot_author()` does?
6. **Places:** birthplace and location are free text ("Hull, Yorkshire, England"); the
   country is the last part. Use the same rule as `milestone_region()` and
   `author_dates(by = "country")`, or clean the data into a country field first?
7. **Return type:** data frames by default (printable, plottable), ids with
   `output = "id"`, like `search_*()`?

## Related

* `author_dates()` and `milestone_dates()` already take subsets and named lists of ids;
  their `by =` groupings and the selection criteria should use the same rules (country,
  region, main aspect).
* A person/organization field in the author table (`issues/MF-check.md`, "Authors") would
  make `select_authors(organization = FALSE)` exact.
* The interactive timeline (`dev/interactive-timeline.md`) needs the same filters for its
  controls.
