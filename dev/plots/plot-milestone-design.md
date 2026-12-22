# `plot_milestone()`: design

Status: phase 1 done (2026-12-22), in 0.4.2.9200: `milestone_dates()`,
`milestone_density()`, `milestone_region()`, tests in `tests/testthat/test-dates-density.R`.
Phase 2 done (2026-12-22): `plot_milestone()` with types "lines", "density", "dots";
`geom_epochs()`; tests in `tests/testthat/test-plot.R`. The "density" rows are drawn with
`geom_ribbon()` from `milestone_density()` (not `ggdist::stat_slab()`), so they use the
same densities as "lines". ggplot2 (>= 3.5.0) in Imports; scales not needed yet.
Phase 3 done (2026-12-22): types "binned" and "raincloud" (dots by `ggdist::geom_dots()`,
cloud by `geom_ribbon()`), "share"; several bandwidths compared as line types in "lines"
and "density" (`bw` and `bw_by` take several values; `bw_by` default is now `"common"`,
not a `match.arg()` choice). Fading of the share plot added later the same day: `fade = 5` (white strips over years with
fewer than 5 expected milestones within one bandwidth either side), with a caption.
MF: keep "dots"; no `autoplot()` method yet.
Also 2026-12-22: class `milestones` for `milestone()` and `search_*(output = "data")`, with
`print()`, `summary()` and `plot()` (= `plot_milestone()`) methods (`R/milestones_class.R`);
`plot_milestone(type = "dots", interactive = TRUE, details = TRUE)` from the code of the
article `exploring-interactivity` (`R/plot_interactive.R`). The article itself is unchanged.
Phase 4 (MF, 2026-12-22): leave the vignettes as they are until the plotting functions are
essentially done; then revise them to use the functions. Replaces the "Priority 1" part of `milestone-plots.md` (separate
`plot_milestone_timeline()` and `plot_milestone_density()`) with one function and a `type`
argument. It is based on the displays tried in `dev/subject-aspect-density.R` and the
base-R plots in `vignette("visualizing-milestones")`.

## Goal

One function to plot **milestones over time**, overall or compared across groups (subject,
aspect, region, or any user grouping), in several forms. The forms should share the same
data preparation, epochs, colours and x axis, so that changing `type` is the only change
needed to see the same data another way. That is also the point of the planned vignette
"Visualizing History: Details Matter".

Author plots (lifespans, timespans) are a separate function, `plot_author()`, later.

## Three layers

1. **Data:** `milestone_dates()` returns one row per milestone (× group), with columns `mid`,
   `year` and `group` (a factor). It is exported, so users can make their own plots.
2. **Computation:** `milestone_density()` returns the densities on a grid of years
   (`group`, `year`, `density`, `count` = density × n, `share`). It is exported, can be
   tested without graphics, and can also be used with base graphics.
3. **Plot:** `plot_milestone()` returns a ggplot object, so users can add layers, themes
   and scales with `+`.

Helpers: `geom_epochs()` (epoch lines and names, a list of layers that can be added to any
ggplot of years) and `milestone_region()` (the Europe / N. America classification from
the vignette, moved into the package).

## Signatures (draft)

```r
milestone_dates(x = milestone(), by = NULL, from = 1500, to = NULL)
#   x  : milestone data frame (or a subset of it), or a vector of mids
#   by : NULL (all), "subject", "aspect", "region", a column name of x, a factor the
#        length of nrow(x), or a named list of mid vectors (list(Playfair = ..., ...))

milestone_density(d, bw = "SJ", bw_by = c("common", "group"), bounds = NULL,
                  adjust = 1, n_grid = 512)
#   d      : result of milestone_dates()
#   bw     : a bandwidth rule ("SJ", "nrd0", ...) or a number of years
#   bw_by  : one bandwidth for all groups (from all dates together) or one per group
#   bounds : boundary correction by reflection at these years (default: the range
#            from..to used in milestone_dates()); NA for none

plot_milestone(x = milestone(), by = NULL,
               type = c("dots", "binned", "density", "lines", "share", "raincloud"),
               from = 1500, to = NULL,
               bw = "SJ", bw_by = "common", adjust = 1,
               scale = c("count", "density", "max"),
               epochs = define_epochs(), epoch_labels = TRUE,
               rug = TRUE, colors = NULL, title = NULL, ...)
```

## The types

| `type` | Display | Groups shown as | From |
|---|---|---|---|
| `"dots"` | jittered strip of dots, one per milestone | rows | vignette dot plot |
| `"binned"` | stacked dot plot in bins (`binwidth`, default 5 years) | rows | `2-dots.png` |
| `"density"` | one density per group, `scale` = count / density / max (a ridgeline when "max") | rows | `1-raincloud.png` without dots |
| `"lines"` | densities overlaid in one panel (count = milestones per year) | colours | `3-lines.png`, vignette fig6-counts |
| `"share"` | share of each group over time, stacked to 100% | stacked areas | `4-share.png` |
| `"raincloud"` | density over a dot strip | rows | `1-raincloud.png` |

With `by = NULL` there is one group (all milestones): "density" and "lines" then give the
vignette's fig5.

**Comparing bandwidths** (as in `5-bandwidth-classes.png`): `bw` may have several values,
for example `bw = c("SJ", 15)` or `bw_by = c("group", "common")`. Each value is drawn as a
different line type, in the "density" and "lines" types only.

## Choices built in from the exploration

* The default `bw_by` is **"common"**: classes are compared at the same resolution (see the
  bandwidth comparison in `dev/subject-aspect-density.md`).
* **Boundary correction** is on by default (reflection at `from` and `to`), so densities
  don't fall off at the ends.
* Densities are **not trimmed** to each group's dates, so groups can be compared at every
  year.
* Colours: Okabe-Ito by default (as in the vignette), with "Other" always grey.
* Rows and legends show n, for example "Physical (n = 69)".

## Implementation notes

* **ggdist** (Imports) does the densities and dots: `density_bounded()` for the
  boundary-corrected densities in every type, `stat_slab()` for "density" and the cloud
  of "raincloud", `stat_dots()` for "binned" and the rain. For "lines" and "share",
  `milestone_density()` calls `density_bounded()` and the result is drawn with
  `geom_line()` / `geom_area()`, so that all types use the same density.
* Epoch names along the top: annotations (`annotate("text")` with `clip = "off"`), not a
  secondary axis, so that users can still set their own `scale_x_continuous()`.
* Both subject and aspect in one figure (as in all the figures so far): two calls combined
  with patchwork, as shown in an example; `plot_milestone()` itself takes one `by`.

## Open questions

Decided by MF, 2026-12-22:

* **ggplot2 and scales in Imports** (not Suggests, not base graphics).
* **ggdist in Imports**, used throughout (no hand-written density or dot stacking).
* **Default bandwidth: one common bandwidth** (`bw_by = "common"`); per group is an option.
* **Scope: milestones over time only.** Author plots later, in `plot_author()`.

* **Keep `"dots"`** beside `"binned"`.
* **Vignettes:** unchanged until the plotting functions are essentially done; then revise
  them to use the functions.
* **No `autoplot()`/`plot()` method yet.** A class for `milestone()`'s result is a separate
  topic.
* (In practice scales was not needed: ggplot2 and ggdist only.)
* **Epoch name sizes:** `geom_epochs()` shrinks names too wide for their epoch, fitted to
  `panel_width` (150 mm), which `plot_milestone()` passes on. Sizes are fixed when the plot
  is made, not when it is drawn, so they suit only one figure width. MF (2026-12-22): this
  may need more thinking (e.g. measure the panel at draw time with a custom grob).

## plot_author() (2026-12-22)

MF agreed: leave organizations out (guessed from the name until there is a field); living
authors as lines to the present with an arrow, left out of the distribution; milestones as
dots on the lifespans; an "age" type. Data step `author_dates()`, one row per author.

* "lifespans": rows packed first fit in order of birth, each life taking the room of its
  name too (0.5 x `label_size` mm a character, at `panel_width`); a name goes left of its
  line, or right if there is no room before `from`. Groups are facets (`space = "free_y"`),
  with the epoch names in the top panel only (`.geom_epochs(panel = )`).
* "distribution": ggdist slab, dots and median with 50%/95% intervals of age at death.
* "age": milestone year vs author's age, loess curve; posthumous milestones as open circles.

## Phases

1. `milestone_dates()`, `milestone_region()`, `milestone_density()` with tests.
2. `plot_milestone()` with "dots", "density", "lines"; `geom_epochs()`.
3. "binned", "share", "raincloud"; bandwidth comparison.
4. Rewrite `vignette("visualizing-milestones")` with these functions (or keep the base-R
   versions there and use the new functions in the "Details Matter" vignette).
