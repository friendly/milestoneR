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
if (FALSE) { # \dontrun{
# Get keywords for a single milestone
get_milestone_keywords(53)

# Get keywords for multiple milestones
get_milestone_keywords(c(53, 54, 55))
} # }
```
