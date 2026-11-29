# Keyword data from the Milestones Project

Retrieve the `keyword` table containing keywords or terms attached to
milestone items as a freeform classification.

## Usage

``` r
keyword()
```

## Format

A data frame. See `keyword()` for details.

## Source

<https://datavis.ca/milestones/>

## Value

A data frame with 335 rows and 2 variables:

- kid:

  keyword id, a numeric vector

- name:

  keyword name, a character vector

## Details

This is a freeform classification listing keywords or terms attached to
milestone items. Use
[`milestone2keyword()`](https://friendly.github.io/milestoneR/reference/milestone2keyword.md)
to link milestones to their keywords.

## See also

[`milestone2keyword()`](https://friendly.github.io/milestoneR/reference/milestone2keyword.md)

## Examples

``` r
if (FALSE) { # \dontrun{
# Get all keywords
kw <- keyword()

# Find keywords containing "chart"
library(dplyr)
kw |> filter(grepl("chart", name, ignore.case = TRUE))
} # }
```
