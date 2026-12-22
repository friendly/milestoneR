# Densities of milestone dates over time

`milestone_density()` estimates how the milestones in each group are
spread over time: a kernel density of their dates, on a common grid of
years, so that the groups can be compared year by year. The density is
also given as a rate (expected milestones per year) and as each group's
share of all milestones in that year.

## Usage

``` r
milestone_density(
  d,
  bw = "SJ",
  bw_by = c("common", "group"),
  adjust = 1,
  bounds = NULL,
  n_grid = 512
)
```

## Arguments

- d:

  The dates, from
  [`milestone_dates()`](https://friendly.github.io/milestoneR/reference/milestone_dates.md).

- bw:

  The bandwidth, in years, or the name of a rule to choose it; see
  Details.

- bw_by:

  `"common"`: one bandwidth for all groups, chosen from all the dates
  together; `"group"`: a bandwidth for each group, from its own dates.

- adjust:

  A factor to multiply the bandwidth by, e.g. `adjust = 2` for a
  smoother density.

- bounds:

  The years at which the densities are corrected for the boundary: two
  numbers, either of which may be `NA` for no correction at that end.
  The default is the range of `d` (its `range` attribute: `from` and
  `to` in
  [`milestone_dates()`](https://friendly.github.io/milestoneR/reference/milestone_dates.md)).
  `bounds = NA` turns off the correction at both ends.

- n_grid:

  The number of years in the grid.

## Value

A data frame with one row for each group and year of the grid, and the
columns

- `group`:

  the group, a factor with the levels of `d$group`

- `year`:

  the year

- `density`:

  the density of the group's dates; it integrates to 1 over the grid

- `count`:

  `density` times the number of milestones in the group: expected
  milestones per year

- `share`:

  the group's share of `count` in that year, summed over groups; `NA`
  where there are none

- `n`:

  the number of milestones in the group

- `bw`:

  the bandwidth used, in years

Groups with fewer than two dates are left out, with a warning. The
bandwidths are also in the attribute `bw`, a named vector.

## Details

**Bandwidth.** How smooth the densities are depends on the bandwidth,
and comparisons between groups depend on the choice of `bw_by`:

- `"common"` (the default) uses one bandwidth for all groups, chosen
  from all the dates together, so every group is shown in the same
  detail.

- `"group"` chooses a bandwidth for each group from its own dates. This
  can differ a lot: with the SJ rule, from about 10 years (subject
  Mathematical) to over 40 (aspect Technology), so that some groups look
  peaked and others flat partly because of the bandwidth.

`bw` is either a number of years or the name of a rule: `"SJ"` (Sheather
& Jones, the default), `"nrd0"`, `"nrd"`, `"ucv"` or `"bcv"` (see
[`stats::bw.SJ()`](https://rdrr.io/r/stats/bandwidth.html)). The
bandwidth is then multiplied by `adjust`.

**Boundaries.** Near the ends of the range of years an ordinary kernel
density falls off, which would suggest fewer milestones at the start and
at the end than there are. The densities are corrected for this at
`bounds` by reflection, with
[`ggdist::density_bounded()`](https://mjskay.github.io/ggdist/reference/density_bounded.html).

**Grid.** All groups are evaluated on the same grid of `n_grid` years,
from the lower to the upper bound, and are not trimmed to each group's
own dates.

## References

Sheather, S. J. and Jones, M. C. (1991). A reliable data-based bandwidth
selection method for kernel density estimation. *Journal of the Royal
Statistical Society, Series B*, **53**, 683–690.

## See also

[`milestone_dates()`](https://friendly.github.io/milestoneR/reference/milestone_dates.md);
[`ggdist::density_bounded()`](https://mjskay.github.io/ggdist/reference/density_bounded.html).

Other milestone plots:
[`author_dates()`](https://friendly.github.io/milestoneR/reference/author_dates.md),
[`geom_epochs()`](https://friendly.github.io/milestoneR/reference/geom_epochs.md),
[`milestone_dates()`](https://friendly.github.io/milestoneR/reference/milestone_dates.md),
[`milestone_region()`](https://friendly.github.io/milestoneR/reference/milestone_region.md),
[`plot_author()`](https://friendly.github.io/milestoneR/reference/plot_author.md),
[`plot_milestone()`](https://friendly.github.io/milestoneR/reference/plot_milestone.md)

## Examples

``` r
d <- milestone_dates(by = "subject")
dens <- milestone_density(d)
attr(dens, "bw")
#>     Physical Mathematical        Human        Other 
#>     15.32438     15.32438     15.32438     15.32438 
head(dens)
#>      group     year      density       count      share  n       bw
#> 1 Physical 1500.000 8.574619e-05 0.005916487 0.08978933 69 15.32438
#> 2 Physical 1500.996 8.649964e-05 0.005968475 0.09058415 69 15.32438
#> 3 Physical 1501.992 8.875206e-05 0.006123892 0.09296794 69 15.32438
#> 4 Physical 1502.988 9.250615e-05 0.006382924 0.09693712 69 15.32438
#> 5 Physical 1503.984 9.776782e-05 0.006745979 0.10250019 69 15.32438
#> 6 Physical 1504.980 1.046123e-04 0.007218252 0.10970512 69 15.32438

# Each subject's own bandwidth: these differ a lot
attr(milestone_density(d, bw_by = "group"), "bw")
#>     Physical Mathematical        Human        Other 
#>     31.78160     10.62943     26.92876     33.79273 

# Milestones per year, in base graphics
cols <- c("#0072B2", "#D55E00", "#009E73", "#999999")
plot(count ~ year, data = dens, type = "n", ylab = "Milestones per year")
for (i in seq_along(levels(dens$group))) {
  g <- dens[dens$group == levels(dens$group)[i], ]
  lines(g$year, g$count, col = cols[i], lwd = 2)
}
legend("topleft", legend = levels(dens$group), col = cols, lwd = 2, bty = "n")
```
