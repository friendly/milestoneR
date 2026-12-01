# Author data from the Milestones Project

Retrieve the `author` table containing information about authors
associated with milestone events in the history of data visualization.

## Usage

``` r
authors()
```

## Format

A data frame. See `authors()` for details.

## Source

The database of the Milestones Project (website:
<https://www.datavis.ca/milestones/>). See Friendly, Sigal &
Harnanansingh (2015),
<https://friendly.github.io/papers/MilestonesProject.pdf>.

## Value

A data frame with 290 rows and 15 variables:

- aid:

  author id, a numeric vector

- prefix:

  name prefix, a character vector

- givennames:

  given names, a character vector

- lname:

  last name, a character vector

- suffix:

  name suffix, a character vector

- lived:

  years lived, a character vector

- birthdate:

  birth date, a Date vector

- birthplace:

  place of birth, a character vector

- birthlat:

  latitude of birthplace, a numeric vector

- birthlong:

  longitude of birthplace, a numeric vector

- deathdate:

  death date, a Date vector

- deathplace:

  place of death, a character vector

- deathlat:

  latitude of deathplace, a numeric vector

- deathlong:

  longitude of deathplace, a numeric vector

- note:

  notes about this author, a character vector

## Examples

``` r
# Get all authors
aut <- authors()

# Authors with a known birthplace
born <- subset(aut, !is.na(birthplace), select = c(givennames, lname, lived, birthplace))
head(born)
#> # A tibble: 6 × 4
#>   givennames lname                            lived       birthplace            
#>   <chr>      <chr>                            <chr>       <chr>                 
#> 1 Edwin A.   Abbott                           1838-1926   Marylebone, Middlesex…
#> 2 Gottfried  Achenwall                        1719-1772   Elbing, Germany       
#> 3 Howard H.  Aiken                            1900-1973   Hoboken, NJ, USA      
#> 4 NA         American Statistical Association 1839-       Boston, USA           
#> 5 NA         Anaximander of Miletus           610BC-546BC Miletus, Ancient Gree…
#> 6 Edgar      Anderson                         1897-1969   Forestville, NY, USA  
```
