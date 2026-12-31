# Milestone data from the Milestones Project

Retrieve the `milestone` table containing milestone events in the
history of data visualization. This is the primary table in the
database. Other tables are linked to it via the `mid` key.

## Usage

``` r
milestone()
```

## Format

A data frame. See `milestone()` for details.

## Source

The database of the Milestones Project (website:
<https://www.datavis.ca/milestones/>). See Friendly, Sigal &
Harnanansingh (2015),
<https://friendly.github.io/papers/MilestonesProject.pdf>.

## Value

A data frame of class
[`milestones`](https://friendly.github.io/milestoneR/reference/milestones.md)
(a tibble), with 296 rows and 14 variables. The class gives short
[`print()`](https://rdrr.io/r/base/print.html),
[`summary()`](https://rdrr.io/r/base/summary.html) and
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) methods; see
[milestones](https://friendly.github.io/milestoneR/reference/milestones.md).

- mid:

  milestone id, a numeric vector

- slug:

  title slug, a character vector

- date_from_numeric:

  numeric start date, a numeric vector

- date_from:

  start date text, a character vector

- date_to_numeric:

  numeric end date, a numeric vector

- date_to:

  end date text, a character vector

- tag:

  tag line, a character vector

- description:

  description of the milestone, a character vector

- location:

  place where the work was most likely done, which may not be where it
  was published, a character vector

- add_date:

  date added to database, a character vector

- modified_date:

  date last modified, a character vector

- status:

  publication status, a character vector

- note:

  notes, a character vector

- extra:

  extra information, a character vector

## Examples

``` r
# Get all milestones
m <- milestone()

# Filter by date: BC milestones
subset(m, date_from_numeric < 0, select = c(slug, date_from, tag))
#> # A tibble: 7 × 3
#>   slug              date_from tag                            
#>   <chr>             <chr>     <chr>                          
#> 1 6200BCUnknown     -6200     Oldest known map?              
#> 2 550BCMiletus      550 BC    1st world map?                 
#> 3 240BCEratosthenes -240      Diameter of earth measured     
#> 4 170BCparchment    170 BC    Invention of parchment         
#> 5 134BCHipparchus   -134      Star chart                     
#> 6 100 BCUnknown     100 BC    The first mechanical calculator
#> 7 11710BCUtrilla    11710 BC  Oldest known palaeolithic map  
```
