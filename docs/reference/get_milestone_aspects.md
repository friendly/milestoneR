# Get aspects associated with milestone(s)

Retrieves aspect information for one or more milestones from the
milestone2aspect table, which already includes aspect names.

## Usage

``` r
get_milestone_aspects(mid)
```

## Arguments

- mid:

  A numeric vector of milestone IDs

## Value

A data frame with columns mid, asid, and aspect

## Examples

``` r
# Get aspects for a single milestone
get_milestone_aspects(53)
#> # A tibble: 1 × 3
#>     mid  asid aspect               
#>   <dbl> <dbl> <chr>                
#> 1    53     2 Statistics & Graphics

# Get aspects for multiple milestones
get_milestone_aspects(c(53, 54, 55))
#> # A tibble: 3 × 3
#>     mid  asid aspect               
#>   <dbl> <dbl> <chr>                
#> 1    53     2 Statistics & Graphics
#> 2    54     3 Technology           
#> 3    55     2 Statistics & Graphics
```
