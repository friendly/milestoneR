# The `milestones` class: print, summarize and plot a set of milestones

[`milestone()`](https://friendly.github.io/milestoneR/reference/milestone.md),
and
[`search_milestones()`](https://friendly.github.io/milestoneR/reference/search_milestones.md),
[`search_keywords()`](https://friendly.github.io/milestoneR/reference/search_keywords.md)
and
[`search_authors()`](https://friendly.github.io/milestoneR/reference/search_authors.md)
with `output = "data"`, return a data frame of milestones with the class
`milestones` (on top of the tibble it is stored as). The class keeps its
columns, and stays when the rows are subset with `[` or
[`subset()`](https://rdrr.io/r/base/subset.html); it gives these
methods:

## Usage

``` r
# S3 method for class 'milestones'
print(x, n = 10, width = getOption("width"), ...)

# S3 method for class 'milestones'
summary(object, ...)

# S3 method for class 'summary.milestones'
print(x, ...)

# S3 method for class 'milestones'
plot(x, ...)
```

## Arguments

- x, object:

  A data frame of milestones, of class `milestones`.

- n:

  The number of milestones to list; `Inf` for all.

- width:

  The width of the listing, in characters; longer tag lines are cut.

- ...:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html):
  arguments to
  [`plot_milestone()`](https://friendly.github.io/milestoneR/reference/plot_milestone.md),
  e.g. `by` and `type`. Not used by
  [`print()`](https://rdrr.io/r/base/print.html) and
  [`summary()`](https://rdrr.io/r/base/summary.html).

## Value

[`print()`](https://rdrr.io/r/base/print.html) returns `x` invisibly.
[`summary()`](https://rdrr.io/r/base/summary.html) returns an object of
class `summary.milestones`: a list with `n` (the number of milestones),
`range` (their first and last dates), and `counts`, a list of tables of
the counts by `epoch`, `subject`, `aspect` and `region`.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) returns a
ggplot object.

## Details

- [`print()`](https://rdrr.io/r/base/print.html): a short listing, one
  line per milestone (its id, date and tag line), and the number of
  milestones and their range of dates. Use
  [`print_milestone()`](https://friendly.github.io/milestoneR/reference/print_milestone.md)
  for the full entries, or
  [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) to see
  the table itself.

- [`summary()`](https://rdrr.io/r/base/summary.html): the number of
  milestones, their range of dates, and the counts by epoch, subject,
  aspect and region.

- [`plot()`](https://rdrr.io/r/graphics/plot.default.html): a plot of
  the milestones over time, by
  [`plot_milestone()`](https://friendly.github.io/milestoneR/reference/plot_milestone.md).

If the columns these methods need are not there (after selecting
columns), [`print()`](https://rdrr.io/r/base/print.html) prints the data
frame as usual; [`summary()`](https://rdrr.io/r/base/summary.html) and
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) need
`date_from_numeric`.

## See also

[`milestone()`](https://friendly.github.io/milestoneR/reference/milestone.md),
[`print_milestone()`](https://friendly.github.io/milestoneR/reference/print_milestone.md),
[`plot_milestone()`](https://friendly.github.io/milestoneR/reference/plot_milestone.md)

## Examples

``` r
ms <- milestone()
ms
#> # 297 milestones, 6200 BC to 2009
#>   1  6200 BC  Oldest known map?
#>   2  550 BC   1st world map?
#>   3  366 BC   1st route map
#>   4  240 BC   Diameter of earth measured
#>   5  170 BC   Invention of parchment
#>   6  134 BC   Star chart
#>   7  105      Invention of paper
#>   8  90       Latitude/longitude
#>   9  950      Diagram: planetary movements
#>  10  1280     Diagram: paired comparisons
#> # ... and 287 more. Full entries: print_milestone(); the table: as.data.frame().
print(ms, n = 3)
#> # 297 milestones, 6200 BC to 2009
#>   1  6200 BC  Oldest known map?
#>   2  550 BC   1st world map?
#>   3  366 BC   1st route map
#> # ... and 294 more. Full entries: print_milestone(); the table: as.data.frame().

# a subset keeps the class
maps <- search_keywords("map", output = "data")
class(maps)
#> [1] "milestones" "tbl_df"     "tbl"        "data.frame"
maps
#> # 34 milestones, 6200 BC to 1991
#>   1  6200 BC  Oldest known map?
#>   2  550 BC   1st world map?
#>   3  366 BC   1st route map
#>   8  90       Latitude/longitude
#>  49  1686     1st weather map
#>  53  1701     1st contour map?
#>  65  1752     Contour map
#>  74  1778     Geological map
#>  76  1782     1st thematic map?
#>  77  1782     First topographical map
#> # ... and 24 more. Full entries: print_milestone(); the table: as.data.frame().
summary(maps)
#> # 34 milestones, 6200 BC to 1991
#> 
#> By epoch:
#>   Prehistory               5
#>   Early maps & diagrams    0
#>   Measurement & theory     1
#>   New graphic forms        6
#>   Modern age               9
#>   Golden Age               9
#>   Dark age                 1
#>   Re-birth                 1
#>   Hi-Dim Vis               2
#>   Digital Age              0
#> 
#> By subject:
#>   Physical       19
#>   Mathematical    1
#>   Human          14
#>   Other           0
#> 
#> By aspect:
#>   Cartography             27
#>   Statistics & Graphics    7
#>   Technology               0
#>   Other                    0
#> 
#> By region:
#>   Europe          24
#>   N. America       3
#>   Other            2
#>   (no location)    5
plot(maps, by = "subject", type = "binned")
```
