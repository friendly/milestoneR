# Plot milestones over time

`plot_milestone()` shows how milestones are spread over time, for all
milestones or compared across groups (subject, aspect, region, or a
grouping of your own), in one of several forms. The forms share the
data, the epochs, the colours and the axis of years, so that changing
`type` shows the same data in another way.

## Usage

``` r
plot_milestone(
  x = milestone(),
  by = NULL,
  type = c("lines", "density", "dots", "binned", "raincloud", "share"),
  from = 1500,
  to = NULL,
  bw = "SJ",
  bw_by = "common",
  adjust = 1,
  scale = c("count", "density", "max"),
  binwidth = NULL,
  fade = 5,
  epochs = define_epochs(),
  epoch_labels = TRUE,
  panel_width = 150,
  rug = TRUE,
  colors = NULL,
  title = NULL,
  seed = 1,
  interactive = FALSE,
  details = TRUE
)
```

## Arguments

- x:

  The milestones: a data frame of milestones, like
  [`milestone()`](https://friendly.github.io/milestoneR/reference/milestone.md)
  or a subset of it, a vector of milestone ids, or the result of
  [`milestone_dates()`](https://friendly.github.io/milestoneR/reference/milestone_dates.md)
  (in which case `by`, `from` and `to` are not used).

- by:

  How to group the milestones; see
  [`milestone_dates()`](https://friendly.github.io/milestoneR/reference/milestone_dates.md).
  `NULL` for all milestones together.

- type:

  The kind of plot: `"lines"`, `"density"`, `"dots"`, `"binned"`,
  `"raincloud"` or `"share"`; see Details.

- from, to:

  The range of years; see
  [`milestone_dates()`](https://friendly.github.io/milestoneR/reference/milestone_dates.md).

- bw, bw_by, adjust:

  The bandwidth of the densities; see
  [`milestone_density()`](https://friendly.github.io/milestoneR/reference/milestone_density.md).
  `bw` and `bw_by` may have more than one value, to compare bandwidths;
  see Details.

- scale:

  How the densities are scaled: `"count"`, `"density"` or `"max"`; see
  Details. Not used for types `"dots"`, `"binned"` and `"share"`.

- binwidth:

  The width of the bins, in years, for types `"binned"` (default 5) and
  `"raincloud"` (default 3).

- fade:

  For `type = "share"`: fade the plot where there are fewer than this
  many milestones within one bandwidth either side of a year (the
  expected number, from the densities), as the shares there rest on only
  a few milestones. The fading grows as the number falls towards 0, and
  a caption says what it means. `0` or `NULL` for none.

- epochs:

  The epochs to mark, as from
  [`define_epochs()`](https://friendly.github.io/milestoneR/reference/epochs.md);
  `NULL` for none.

- epoch_labels:

  Show the names of the epochs along the top?

- panel_width:

  The width of the plot's panel, in mm, that the epoch names are fitted
  to: names too wide for their epoch are drawn smaller; see
  [`geom_epochs()`](https://friendly.github.io/milestoneR/reference/geom_epochs.md).
  The default suits a figure about 7 inches wide; use e.g. 220 for 10
  inches, or `Inf` to draw all names at full size.

- rug:

  Show the dates of the milestones as a rug (types `"lines"`,
  `"density"` and `"share"`)?

- colors:

  Colours for the groups: a vector, named by group or in the order of
  the groups. By default the Okabe-Ito colours, with a group `"Other"`
  in grey.

- title:

  The title of the plot. `NULL` gives a title from `by`, e.g.
  "Milestones by subject"; `NA` or `""` for none.

- seed:

  The random seed for the jitter of `type = "dots"`, so that the plot is
  the same each time. The random number generator of the session is not
  affected.

- interactive:

  For `type = "dots"`: make an interactive plot? See Details.

- details:

  For an interactive plot: show the full entry of a milestone in a box
  under the plot when its dot is clicked?

## Value

A ggplot object; for an interactive plot, a ggiraph widget, or with
`details = TRUE`, the widget and the box for the details as an
[`htmltools::tagList()`](https://rstudio.github.io/htmltools/reference/tagList.html),
which prints in the viewer and in an HTML document.

## Details

The types:

- `"lines"`: the densities of the groups, overlaid in one panel. With
  `scale = "count"` (the default) the curves are expected milestones per
  year, so the groups can be compared directly at any year. With
  `by = NULL` this is the density of all milestones.

- `"density"`: one density for each group, in its own row (a ridgeline
  plot), with a rug of the milestones' dates under it.

- `"dots"`: one dot for each milestone, in a row for each group,
  jittered vertically so that milestones close in time can be told
  apart. With `interactive = TRUE` it can be explored with the mouse;
  see below.

- `"binned"`: one dot for each milestone, stacked in bins of `binwidth`
  years: exact counts, without smoothing or jitter (a dot plot, drawn
  with
  [`ggdist::geom_dots()`](https://mjskay.github.io/ggdist/reference/geom_dots.html)).
  Stacks that would be too high for their row are squeezed to fit.

- `"raincloud"`: in each row, the density (the cloud) above the binned
  dots of the milestones (the rain).

- `"share"`: each group's share of the milestones over time, stacked to
  100%. This shows the mix of groups in each period, but not how many
  milestones there were: a share of very few milestones looks as solid
  as a share of many. So the plot is faded where there are few
  milestones (see `fade`), and the rug shows where the milestones are.

**Scaling** (types `"lines"`, `"density"` and `"raincloud"`): a density
has area 1, so it shows *when* a group's milestones happened, not *how
many* there were.

- `"count"`: the density times the number of milestones in the group:
  milestones per year. Large groups look large, small groups may look
  flat.

- `"density"`: the density itself (area 1). Groups of different sizes
  look alike in size.

- `"max"`: each density divided by its own maximum, so each group fills
  its row and only the shape can be compared.

**Bandwidth and boundaries**: see
[`milestone_density()`](https://friendly.github.io/milestoneR/reference/milestone_density.md).
By default one bandwidth is used for all groups (`bw_by = "common"`), so
that the groups are shown in the same detail.

**Comparing bandwidths** (types `"lines"` and `"density"`): give `bw` or
`bw_by` more than one value, e.g. `bw_by = c("group", "common")` or
`bw = c(10, 30)`, to draw the densities for each, in different line
types. With type `"density"` the first is filled and the others are
drawn as lines over it.

**Interactive plot** (`type = "dots"`, `interactive = TRUE`): the plot
is made into an HTML widget with ggiraph, for the RStudio viewer, a
browser, or an HTML document (R Markdown, Quarto, a pkgdown site).
Hovering over a dot shows the milestone's date, tag line, authors and
location, and fades the other dots; the plot can be zoomed. With
`details = TRUE`, clicking a dot shows the milestone's full entry (as
from
[`print_milestone()`](https://friendly.github.io/milestoneR/reference/print_milestone.md)
with `result = "html"`) in a box under the plot. This needs the packages
ggiraph, htmltools and jsonlite.

The result is a ggplot object, so it can be changed by adding layers,
scales or themes with `+`. The epoch names are drawn above the panel,
outside the plot region (`coord_cartesian(clip = "off")`); with a title,
the title is moved up to make room for them.

## See also

[`milestone_dates()`](https://friendly.github.io/milestoneR/reference/milestone_dates.md),
[`milestone_density()`](https://friendly.github.io/milestoneR/reference/milestone_density.md),
[`geom_epochs()`](https://friendly.github.io/milestoneR/reference/geom_epochs.md)

Other milestone plots:
[`author_dates()`](https://friendly.github.io/milestoneR/reference/author_dates.md),
[`geom_epochs()`](https://friendly.github.io/milestoneR/reference/geom_epochs.md),
[`milestone_dates()`](https://friendly.github.io/milestoneR/reference/milestone_dates.md),
[`milestone_density()`](https://friendly.github.io/milestoneR/reference/milestone_density.md),
[`milestone_region()`](https://friendly.github.io/milestoneR/reference/milestone_region.md),
[`plot_author()`](https://friendly.github.io/milestoneR/reference/plot_author.md)

## Examples

``` r
# All milestones from 1500 on
plot_milestone()


# Compare subjects: milestones per year
plot_milestone(by = "subject")


# The same, one row for each subject; then each scaled to its own maximum
plot_milestone(by = "subject", type = "density")

plot_milestone(by = "subject", type = "density", scale = "max")


# Every milestone, by aspect: jittered, then stacked in 5-year bins
plot_milestone(by = "aspect", type = "dots")

plot_milestone(by = "aspect", type = "binned")


# Density and dots together
plot_milestone(by = "subject", type = "raincloud")


# The mix of subjects over time
plot_milestone(by = "subject", type = "share")


# Each group's own bandwidth, against one for all
plot_milestone(by = "aspect", type = "density", bw_by = c("group", "common"),
               scale = "max")


# Interactive: hover over a dot, click it for the full entry
if (interactive() && requireNamespace("ggiraph", quietly = TRUE)) {
  plot_milestone(by = "aspect", type = "dots", interactive = TRUE)
}

# Europe and North America since 1700, without the epochs (with a warning that the only
# milestone from elsewhere is left out)
plot_milestone(by = "region", from = 1700, epochs = NULL)
#> Warning: Left out, with fewer than two milestones: Other


# Subject and aspect together, with patchwork
if (requireNamespace("patchwork", quietly = TRUE)) {
  library(patchwork)
  plot_milestone(by = "subject", type = "density") /
    plot_milestone(by = "aspect", type = "density")
}
```
