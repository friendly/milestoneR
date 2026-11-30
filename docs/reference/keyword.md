# Keyword data from the Milestones Project

Retrieve the `keyword` table containing keywords or terms attached to
milestone items as a free-form classification.

## Usage

``` r
keyword()
```

## Format

A data frame. See `keyword()` for details.

## Source

The database of the Milestones Project (website:
`https://www.datavis.ca/milestones/`). See Friendly, Sigal &
Harnanansingh (2015),
<https://friendly.github.io/papers/MilestonesProject.pdf>.

## Value

A data frame with 335 rows and 2 variables:

- kid:

  keyword id, a numeric vector

- name:

  keyword name, a character vector

## Details

This is a free-form classification listing keywords or terms attached to
milestone items. Use
[`milestone2keyword()`](https://friendly.github.io/milestoneR/reference/milestone2keyword.md)
to link milestones to their keywords.

## See also

[`milestone2keyword()`](https://friendly.github.io/milestoneR/reference/milestone2keyword.md)

## Examples

``` r
# Get all keywords
kw <- keyword()

# Find keywords containing "chart"
subset(kw, grepl("chart", name, ignore.case = TRUE))
#> # A tibble: 10 × 2
#>      kid name             
#>    <dbl> <chr>            
#>  1    11 bar chart        
#>  2    28 chart!correlation
#>  3    29 chart!gantt      
#>  4    30 chart!polar      
#>  5    31 chart!regression 
#>  6    32 chartbook        
#>  7    93 gantt chart      
#>  8   202 pie chart        
#>  9   245 star chart       
#> 10   325 buble chart      
```
