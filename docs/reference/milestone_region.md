# Region of milestones

`milestone_region()` classifies milestones by where they were developed,
from their `location`: Europe, North America, or elsewhere. This is the
classification used in
[`vignette("visualizing-milestones")`](https://friendly.github.io/milestoneR/articles/visualizing-milestones.md)
to compare Europe and North America (cf. Friendly, 2005, Fig. 6).

## Usage

``` r
milestone_region(x = milestone())
```

## Arguments

- x:

  A data frame of milestones, like
  [`milestone()`](https://friendly.github.io/milestoneR/reference/milestone.md)
  or a subset of it, with the column `location`.

## Value

A factor with levels `"Europe"`, `"N. America"` and `"Other"`, one value
for each row of `x`.

## Details

The country is taken as the last part of the `location`, after the last
comma. Locations in the UK and the rest of Europe (including Russia)
count as `"Europe"`, those in the USA and Canada as `"N. America"`.
Other locations (e.g. China, Israel, Libya, New Zealand and Turkey) are
`"Other"`; milestones without a location are `NA`.

## References

Friendly, M. (2005). Milestones in the history of data visualization: A
case study in statistical historiography. In C. Weihs and W. Gaul
(eds.), *Classification: The Ubiquitous Challenge*, 34–52. Springer.

## See also

Other milestone plots:
[`author_dates()`](https://friendly.github.io/milestoneR/reference/author_dates.md),
[`geom_epochs()`](https://friendly.github.io/milestoneR/reference/geom_epochs.md),
[`milestone_dates()`](https://friendly.github.io/milestoneR/reference/milestone_dates.md),
[`milestone_density()`](https://friendly.github.io/milestoneR/reference/milestone_density.md),
[`plot_author()`](https://friendly.github.io/milestoneR/reference/plot_author.md),
[`plot_milestone()`](https://friendly.github.io/milestoneR/reference/plot_milestone.md)

## Examples

``` r
ms <- milestone()
table(milestone_region(ms), useNA = "ifany")
#> 
#>     Europe N. America      Other       <NA> 
#>        171         89          8         29 
```
