# Get keywords associated with milestone(s)

Retrieves keyword information for one or more milestones from the
milestone2keyword table, which already includes keyword names.

## Usage

``` r
get_milestone_keywords(mid)
```

## Arguments

- mid:

  A numeric vector of milestone IDs

## Value

A data frame with columns mid, kid, and keyword

## Examples

``` r
# Get keywords for a single milestone
get_milestone_keywords(53)
#> # A tibble: 2 × 3
#>     mid   kid keyword    
#>   <dbl> <dbl> <chr>      
#> 1    53    38 contour map
#> 2    53   128 isogonic   

# Get keywords for multiple milestones
get_milestone_keywords(c(53, 54, 55))
#> # A tibble: 4 × 3
#>     mid   kid keyword             
#>   <dbl> <dbl> <chr>               
#> 1    53    38 contour map         
#> 2    53   128 isogonic            
#> 3    54   213 printing!three-color
#> 4    55   238 significance test   
```
