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
if (FALSE) { # \dontrun{
# Get aspects for a single milestone
get_milestone_aspects(53)

# Get aspects for multiple milestones
get_milestone_aspects(c(53, 54, 55))
} # }
```
