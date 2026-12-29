# Search milestones by keyword

Search for milestones that have been tagged with specific keywords.

## Usage

``` r
search_keywords(
  pattern,
  ignore.case = TRUE,
  output = c("mid", "print", "data"),
  ...
)
```

## Arguments

- pattern:

  Character string or regular expression to match against keywords

- ignore.case:

  Logical; if TRUE (default), case is ignored during matching

- output:

  Output format: "mid" returns milestone IDs (default), "print" prints
  formatted milestones, "data" returns milestone data frame

- ...:

  Additional arguments passed to
  [`print_milestone()`](https://friendly.github.io/milestoneR/reference/print_milestone.md)
  when output = "print"

## Value

Depends on `output` parameter (see
[`search_milestones()`](https://friendly.github.io/milestoneR/reference/search_milestones.md))

## Details

This is a convenience function that searches the keyword field in the
milestone2keyword table and returns matching milestones.

## Examples

``` r
# Find milestones tagged with "contour"
search_keywords("contour")
#> [1]  65 117 145  83  53

# Find milestones with statistical keywords
search_keywords("statistic")
#>  [1] 107 172 181 228 232  61  98  44 126 198

# Print formatted results
search_keywords("visualization", output = "print")
#> No milestones found with keyword matching: visualization
```
