# Search milestones by author

Search for milestones associated with authors whose names match a
pattern.

## Usage

``` r
search_authors(
  pattern,
  name_fields = c("givennames", "lname"),
  ignore.case = TRUE,
  output = c("mid", "print", "data"),
  ...
)
```

## Arguments

- pattern:

  Character string or regular expression to match against author names

- name_fields:

  Character vector specifying which name fields to search. Options:
  "givennames", "lname" (last name), "prefix", "suffix". Default is
  c("givennames", "lname").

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

This function searches author names and returns milestones associated
with matching authors. The search is performed across specified name
fields, and a milestone is returned if ANY associated author matches.

## Examples

``` r
# Find milestones by Halley
search_authors("Halley")
#> [1] 48 49 51 52 53

# Find milestones by authors with "John" in their name
search_authors("John")
#>  [1]  55 119 158 180 216 224 249 251 252 266  31 106 242 247 281  44 260  84 219
#> [20] 236 126

# Search only last names
search_authors("Playfair", name_fields = "lname")
#> [1] 80 89

# Print formatted results
search_authors("Nightingale", output = "print")
#> [1857] Coxcombs
#> Authors: Florence Nightingale
#> 
#> Polar area charts, known as "coxcombs" (used in a campaign to improve sanitary conditions of army)
#> 
#> Location: England, UK
#> Keywords: chart!polar, coordinates!polar, coxcomb
#> Subjects: Human
#> Aspects: Statistics & Graphics
#> 
#> Media:
#>   - [image] re-creation of a coxcomb
#>   - [image] Nightingale coxcomb
#>   - [image] Nightingale portrait
#>   - [link] JSE article: A Dialogue with Florence Nightingale
#>   - [link] Florence Nightingale's Statistical Diagrams
#>   - [link] Florence Nightingale by I. Bernard Cohen
#>   - [image] Coxcomb of Cholera deaths by William Farr
#>   - [image] Coxcomb of London Plague by William Farr
#>   - [link] Graphs by Andre-Michel Guerry in 1829
#>   - [image] William Farr portrait
#> 
#> Note: Florence Nightingale is often credited with the invention of this form of a polar area chart,
#> however it is likely that she got the idea from William Farr.  The earliest known use of this
#> graphic form is by Andre-Michel Guerry in 1829.
#> See the link above.
#> 
#> References:
#>   - Nightingale, Florence. (1857). _Mortality of the British Army_. London: Harrison and Sons
#>   - Farr, William. (1852). _Report on the Mortality from Cholera in England, 1848-1849_. London: HMSO 
```
