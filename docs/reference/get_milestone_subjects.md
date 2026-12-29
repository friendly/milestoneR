# Get subjects associated with milestone(s)

Retrieves subject information for one or more milestones from the
milestone2subject table, which already includes subject names.

## Usage

``` r
get_milestone_subjects(mid)
```

## Arguments

- mid:

  A numeric vector of milestone IDs

## Value

A data frame with columns mid, sid, and subject

## Examples

``` r
# Get subjects for a single milestone
get_milestone_subjects(53)
#> # A tibble: 1 × 3
#>     mid   sid subject 
#>   <dbl> <dbl> <chr>   
#> 1    53     1 Physical

# Get subjects for multiple milestones
get_milestone_subjects(c(53, 54, 55))
#> # A tibble: 3 × 3
#>     mid   sid subject 
#>   <dbl> <dbl> <chr>   
#> 1    53     1 Physical
#> 2    54     3 Other   
#> 3    55     1 Physical
```
