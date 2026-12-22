# Plot the lives of milestone authors

`plot_author()` shows when the authors of milestones lived, how long
they lived, and how old they were when they made their milestones, for
all authors or compared across groups (country or region of birth,
subject or aspect of their milestones, or a grouping of your own). It
goes with
[`plot_milestone()`](https://friendly.github.io/milestoneR/reference/plot_milestone.md):
the same epochs, colours and axis of years.

## Usage

``` r
plot_author(
  x = authors(),
  by = NULL,
  type = c("lifespans", "distribution", "age"),
  from = 1500,
  to = NULL,
  pack = TRUE,
  labels = TRUE,
  label_size = 2.2,
  milestones = TRUE,
  epochs = define_epochs(),
  epoch_labels = TRUE,
  panel_width = 150,
  colors = NULL,
  title = NULL
)
```

## Arguments

- x:

  The authors: a data frame like
  [`authors()`](https://friendly.github.io/milestoneR/reference/authors.md)
  or a subset of it, a vector of author ids, or the result of
  [`author_dates()`](https://friendly.github.io/milestoneR/reference/author_dates.md)
  (in which case `by` is not used).

- by:

  How to group the authors; see
  [`author_dates()`](https://friendly.github.io/milestoneR/reference/author_dates.md):
  `"country"`, `"region"`, `"subject"`, `"aspect"`, a column, a vector
  or a named list. `NULL` for all together.

- type:

  The kind of plot: `"lifespans"`, `"distribution"` or `"age"`; see
  Details.

- from, to:

  The range of years. `to = NULL` is the current year.

- pack:

  For `type = "lifespans"`: put lives that don't overlap (with their
  names) in the same row?

- labels:

  For `type = "lifespans"`: show the authors' names?

- label_size:

  The size of the names, in mm.

- milestones:

  For `type = "lifespans"`: show the authors' milestones as dots?

- epochs, epoch_labels, panel_width:

  The epochs to mark, and their names; see
  [`plot_milestone()`](https://friendly.github.io/milestoneR/reference/plot_milestone.md)
  and
  [`geom_epochs()`](https://friendly.github.io/milestoneR/reference/geom_epochs.md).
  Not used for `type = "distribution"`. `panel_width` is also used to
  fit the names in packed rows.

- colors:

  Colours for the groups; see
  [`plot_milestone()`](https://friendly.github.io/milestoneR/reference/plot_milestone.md).

- title:

  The title. `NULL` gives one from `type` and `by`; `NA` or `""` for
  none.

## Value

A ggplot object.

## Details

The types:

- `"lifespans"`: a line for each author from birth to death, as in
  Joseph Priestley's *Chart of Biography* (1765), with the author's name
  at its left and the author's milestones as dots on it. Authors still
  living have a line to the present, ending in an arrow. With
  `pack = TRUE` (the default) lives that don't overlap share a row, as
  in Priestley's chart, so that many authors fit; with `pack = FALSE`
  each author has a row, in order of birth. With groups, each group has
  a panel.

- `"distribution"`: the distribution of the authors' ages at death, for
  each group: the density, a dot for each author, and the median with
  the middle 50% and 95%. Authors still living are left out.

- `"age"`: each milestone at its date (x) and its author's age then (y),
  with a smooth curve (loess) of age over time. A milestone published
  after its author died (e.g. Bayes' essay, 1763) is drawn as an open
  circle.

Only authors whose years of birth and death are known (or who are still
living), and whose lives overlap the range of years `from`, `to`, can be
shown; the others are counted in a message. Organizations are left out;
see
[`author_dates()`](https://friendly.github.io/milestoneR/reference/author_dates.md).

The height of the figure is yours to choose: for all authors with
`type = "lifespans"`, about 9 to 12 inches.

## See also

[`author_dates()`](https://friendly.github.io/milestoneR/reference/author_dates.md),
[`plot_milestone()`](https://friendly.github.io/milestoneR/reference/plot_milestone.md)

Other milestone plots:
[`author_dates()`](https://friendly.github.io/milestoneR/reference/author_dates.md),
[`geom_epochs()`](https://friendly.github.io/milestoneR/reference/geom_epochs.md),
[`milestone_dates()`](https://friendly.github.io/milestoneR/reference/milestone_dates.md),
[`milestone_density()`](https://friendly.github.io/milestoneR/reference/milestone_density.md),
[`milestone_region()`](https://friendly.github.io/milestoneR/reference/milestone_region.md),
[`plot_milestone()`](https://friendly.github.io/milestoneR/reference/plot_milestone.md)

## Examples

``` r
# All authors since 1500 need a tall figure, about 10 by 11 inches:
# plot_author()

# Authors of milestones on human subjects (population, economics, health, ...)
human <- author_dates(by = "subject")
human <- human[human$group == "Human", ]
plot_author(human, from = 1700,
            title = "Lives of authors of milestones on human subjects")
#> 4 authors not shown (unknown years, or outside 1700-2026).


# A few authors, one row each
au <- authors()
some <- au$aid[au$lname %in% c("Priestley", "Playfair", "Minard", "Nightingale",
                               "Galton", "Tukey", "Tufte")]
plot_author(some, pack = FALSE, from = 1700, label_size = 3)
#> 1 author not shown (unknown years, or outside 1700-2026).


# How long did they live? How old were they at their milestones?
plot_author(by = "region", type = "distribution")
#> 27 authors not shown (unknown years, still living, or outside 1500-2026).
#> 55 authors with no region not shown.

plot_author(type = "age")
#> 58 authors not shown (unknown years, or outside 1500-2026).
```
