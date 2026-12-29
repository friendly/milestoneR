# Get authors associated with milestone(s)

Retrieves author information for one or more milestones by joining the
milestone2author linking table with the author table.

## Usage

``` r
get_milestone_authors(mid)
```

## Arguments

- mid:

  A numeric vector of milestone IDs

## Value

A data frame with columns from both milestone2author and author tables,
including mid, aid, and all author fields (prefix, givennames, lname,
etc.)

## Examples

``` r
# Get authors for a single milestone
get_milestone_authors(53)
#>   aid mid prefix givennames  lname suffix     lived  birthdate
#> 1 126  53   <NA>     Edmond Halley   <NA> 1656-1742 1656-11-08
#>                        birthplace birthlat  birthlong  deathdate
#> 1 Haggerston, Shoreditch, England 51.52484 -0.0811906 1742-01-14
#>           deathplace deathlat deathlong note lnames
#> 1 Greenwich, England 51.48306 -0.004151 <NA> Halley

# Get authors for multiple milestones
get_milestone_authors(c(53, 54, 55))
#>   aid mid prefix     givennames     lname suffix     lived  birthdate
#> 2 126  53   <NA>         Edmond    Halley   <NA> 1656-1742 1656-11-08
#> 3 176  54   <NA> Jacob Cristoph   Le Blon   <NA> 1667-1741 1667-05-23
#> 1  13  55   <NA>           John Arbuthnot   <NA> 1667-1735 1667-04-01
#>                          birthplace birthlat  birthlong  deathdate
#> 2   Haggerston, Shoreditch, England 51.52484 -0.0811906 1742-01-14
#> 3        Frankfurt am Main, Germany 50.11092  8.6821267 1741-05-15
#> 1 Inverbervie, Kincardine, Scotland 56.06896 -3.7166920 1735-02-27
#>           deathplace deathlat  deathlong note    lnames
#> 2 Greenwich, England 51.48306 -0.0041510 <NA>    Halley
#> 3      Paris, France 48.85661  2.3522219 <NA>   Le Blon
#> 1    London, England 51.50733 -0.1276831 <NA> Arbuthnot
```
