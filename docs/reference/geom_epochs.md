# Epochs in a plot of years

`geom_epochs()` marks the epochs of the history of data visualization in
a ggplot whose x axis is years: dashed lines at the boundaries between
epochs, and the names of the epochs along the top.
[`plot_milestone()`](https://friendly.github.io/milestoneR/reference/plot_milestone.md)
uses it, and it can be added to any ggplot of years with `+`.

## Usage

``` r
geom_epochs(
  epochs = define_epochs(),
  labels = TRUE,
  xlim = NULL,
  colour = "grey60",
  linetype = "dashed",
  linewidth = 0.3,
  size = 3.2,
  label_colour = "grey30",
  panel_width = 150,
  min_size = 2
)
```

## Arguments

- epochs:

  The epochs, as from
  [`define_epochs()`](https://friendly.github.io/milestoneR/reference/epochs.md).

- labels:

  Show the names of the epochs?

- xlim:

  The range of years in the plot, if it is smaller than the range of the
  epochs: only the boundaries inside it are drawn, and the names are
  centred on the part of each epoch inside it. `NULL` for the range of
  the epochs.

- colour, linetype, linewidth:

  The look of the boundary lines.

- size, label_colour:

  The size (in mm, as for
  [`ggplot2::geom_text()`](https://ggplot2.tidyverse.org/reference/geom_text.html))
  and colour of the names.

- panel_width:

  The width of the plot's panel, in mm, that the names are fitted to. A
  name too wide for its epoch at this width is drawn smaller, down to
  `min_size`. The default, 150 mm, suits a figure about 7 inches wide;
  use a smaller value for a narrower figure, or `Inf` to draw all names
  at `size`.

- min_size:

  The smallest size for the names of narrow epochs.

## Value

A list of ggplot components, to add to a plot with `+`.

## Details

The names are drawn above the panel, so the plot needs room at the top:
a title with a bottom margin, or a top plot margin, of about 30 points
(see the example). They are broken into two lines, at the space or
hyphen nearest the middle; the names of epochs that are still too narrow
for them (such as the 25-year epochs after 1950) are drawn smaller (see
`panel_width`). To draw them outside the panel, `geom_epochs()` adds
`coord_cartesian(clip = "off")`, which replaces another Cartesian
coordinate system in the plot.

## See also

[`define_epochs()`](https://friendly.github.io/milestoneR/reference/epochs.md),
[`plot_milestone()`](https://friendly.github.io/milestoneR/reference/plot_milestone.md)

Other milestone plots:
[`author_dates()`](https://friendly.github.io/milestoneR/reference/author_dates.md),
[`milestone_dates()`](https://friendly.github.io/milestoneR/reference/milestone_dates.md),
[`milestone_density()`](https://friendly.github.io/milestoneR/reference/milestone_density.md),
[`milestone_region()`](https://friendly.github.io/milestoneR/reference/milestone_region.md),
[`plot_author()`](https://friendly.github.io/milestoneR/reference/plot_author.md),
[`plot_milestone()`](https://friendly.github.io/milestoneR/reference/plot_milestone.md)

## Examples

``` r
library(ggplot2)
d <- milestone_dates()
ggplot(d, aes(x = year)) +
  geom_epochs(xlim = c(1500, 2010)) +
  geom_histogram(binwidth = 10, boundary = 1500, fill = "grey60") +
  scale_x_continuous(limits = c(1500, 2010), expand = expansion(0)) +
  theme_minimal() +
  theme(plot.margin = margin(t = 30, r = 10, b = 5, l = 5))
```
