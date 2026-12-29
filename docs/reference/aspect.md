# Aspect classification data from the Milestones Project

Retrieve the `aspect` table containing aspect classifications that
indicate the role milestone events played in the history of data
visualization.

## Usage

``` r
aspect()
```

## Format

A data frame. See `aspect()` for details.

## Source

The database of the Milestones Project (website:
<https://www.datavis.ca/milestones/>). See Friendly, Sigal &
Harnanansingh (2015),
<https://friendly.github.io/papers/MilestonesProject.pdf>.

## Value

A data frame with 4 rows and 2 variables:

- asid:

  aspect id, a numeric vector

- name:

  aspect name (Cartography, Statistics & Graphics, Technology, Other), a
  character vector

## Details

The aspect classification indicates the role an event played in the
history of data visualization. Use
[`milestone2aspect()`](https://friendly.github.io/milestoneR/reference/milestone2aspect.md)
to link milestones to their aspects.

## See also

[`milestone2aspect()`](https://friendly.github.io/milestoneR/reference/milestone2aspect.md)

## Examples

``` r
# Get all aspects
aspect()
#> # A tibble: 4 × 2
#>    asid name                 
#>   <dbl> <chr>                
#> 1     1 Cartography          
#> 2     2 Statistics & Graphics
#> 3     3 Technology           
#> 4     4 Other                
```
