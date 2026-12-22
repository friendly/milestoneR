# Dates of milestones, by group

`milestone_dates()` gives the date of each milestone, with the group it
belongs to: its subject, its aspect, its region, or a grouping of your
own. It is the data step for plots of milestones over time, and for
[`milestone_density()`](https://friendly.github.io/milestoneR/reference/milestone_density.md).

## Usage

``` r
milestone_dates(x = milestone(), by = NULL, from = 1500, to = NULL)
```

## Arguments

- x:

  The milestones: a data frame of milestones, like
  [`milestone()`](https://friendly.github.io/milestoneR/reference/milestone.md)
  or a subset of it (it needs the columns `mid` and
  `date_from_numeric`), or a vector of milestone ids (`mid`). The
  default is all milestones.

- by:

  How to group the milestones:

  - `NULL`: one group, `"All"`.

  - `"subject"` or `"aspect"`: the milestone's subject or aspect, from
    [`milestone2subject()`](https://friendly.github.io/milestoneR/reference/milestone2subject.md)
    or
    [`milestone2aspect()`](https://friendly.github.io/milestoneR/reference/milestone2aspect.md).
    The levels are in a fixed order, with `"Other"` last.

  - `"region"`: where the milestone was developed, from
    [`milestone_region()`](https://friendly.github.io/milestoneR/reference/milestone_region.md).

  - The name of another column of `x`.

  - A vector or factor, one value for each row of `x`.

  - A named list of vectors of milestone ids, one for each group, e.g.
    `list(Playfair = c(...), Minard = c(...))`.

- from, to:

  The range of years to keep. `from` defaults to 1500, before which
  there are few milestones; use `-Inf` for all. `to = NULL` keeps all
  later milestones.

## Value

A data frame with one row for each milestone in each of its groups, and
the columns

- `mid`:

  milestone id

- `year`:

  the date of the milestone, as a number

- `group`:

  the group, a factor

It has two attributes: `by`, a description of the grouping (used for
titles and legends), and `range`, the years `from` and `to` (with
`to = NULL` replaced by the last year in the data).
[`milestone_density()`](https://friendly.github.io/milestoneR/reference/milestone_density.md)
uses `range` for the boundaries of the densities.

## Details

The date of a milestone is its start date, `date_from_numeric` in
[`milestone()`](https://friendly.github.io/milestoneR/reference/milestone.md).
Milestones without a date, without a group (for example a milestone that
has no aspect), or outside the range `from`..`to` are left out.

A milestone may belong to more than one group (when `by` is a list of
milestone ids that overlap, or if a milestone has two subjects); it then
has one row for each group.

## See also

[`milestone_density()`](https://friendly.github.io/milestoneR/reference/milestone_density.md)
for densities of these dates;
[`milestone_region()`](https://friendly.github.io/milestoneR/reference/milestone_region.md);
[`define_epochs()`](https://friendly.github.io/milestoneR/reference/epochs.md)
for the epochs of the history of data visualization.

Other milestone plots:
[`author_dates()`](https://friendly.github.io/milestoneR/reference/author_dates.md),
[`geom_epochs()`](https://friendly.github.io/milestoneR/reference/geom_epochs.md),
[`milestone_density()`](https://friendly.github.io/milestoneR/reference/milestone_density.md),
[`milestone_region()`](https://friendly.github.io/milestoneR/reference/milestone_region.md),
[`plot_author()`](https://friendly.github.io/milestoneR/reference/plot_author.md),
[`plot_milestone()`](https://friendly.github.io/milestoneR/reference/plot_milestone.md)

## Examples

``` r
d <- milestone_dates(by = "subject")
head(d)
#>   mid year    group
#> 1  18 1533 Physical
#> 2  19 1545 Physical
#> 3  21 1556 Physical
#> 4  24 1570 Physical
#> 5  25 1572 Physical
#> 6  28 1603 Physical
table(d$group)
#> 
#>     Physical Mathematical        Human        Other 
#>           69          125           60           26 

# by region, and by a grouping of your own
table(milestone_dates(by = "region")$group)
#> 
#>     Europe N. America      Other 
#>        162         89          2 

ms <- milestone()
maps <- search_keywords("map")
others <- setdiff(ms$mid, maps)
d <- milestone_dates(by = list(Maps = maps, Others = others))
tapply(d$year, d$group, median)
#>   Maps Others 
#>   1837   1878 
```
