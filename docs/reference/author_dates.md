# Lives of milestone authors

`author_dates()` gives the years of birth and death of milestone
authors, their lifespans, the dates of their milestones, and a group
they belong to (their country, region, or the subject or aspect of their
milestones). It is the data step for
[`plot_author()`](https://friendly.github.io/milestoneR/reference/plot_author.md),
as
[`milestone_dates()`](https://friendly.github.io/milestoneR/reference/milestone_dates.md)
is for
[`plot_milestone()`](https://friendly.github.io/milestoneR/reference/plot_milestone.md).

## Usage

``` r
author_dates(x = authors(), by = NULL, organizations = FALSE, min_n = 5)
```

## Arguments

- x:

  The authors: a data frame like
  [`authors()`](https://friendly.github.io/milestoneR/reference/authors.md)
  or a subset of it, or a vector of author ids (`aid`). The default is
  all authors.

- by:

  How to group the authors; see Details. `NULL` for one group, `"All"`.

- organizations:

  Keep authors that are organizations? See Details.

- min_n:

  For `by = "country"`: countries with fewer authors are pooled as
  "Other".

## Value

A data frame with one row per author, and the columns

- `aid`:

  author id

- `name`:

  "Family, Given", e.g. "Playfair, William"

- `birth`, `death`:

  years of birth and death (negative for BC); `death` is `NA` for an
  author still living

- `lifespan`:

  in years; `NA` unless both are known

- `living`:

  `TRUE` for an author recorded as still living (`lived` like `"1945-"`)

- `organization`:

  `TRUE` for an organization

- `milestones`:

  a list: the dates of the author's milestones

- `first`:

  the date of the author's first milestone

- `group`:

  the group, a factor

with the attribute `by`, a description of the grouping.

## Details

**Years.** The years of birth and death come from the `lived` field of
[`authors()`](https://friendly.github.io/milestoneR/reference/authors.md),
e.g. `"1759-1823"`, `"1945-"` (still living), `"c. 1930-2010"`,
`"610BC-546BC"` or `"190-120BC"` (both years BC). Years BC are negative.
Vague values such as `"1700s"`, or a single year, give `NA`. Where both
exact dates are known (`birthdate`, `deathdate`), the lifespan is
computed from them; otherwise from the years.

**Organizations.** Some "authors" are organizations, such as the
American Statistical Association or the U.S. Bureau of the Census, whose
`lived` gives the years they were founded (and dissolved). They are
recognized as authors without given names whose name contains a word
such as "Association", "Society", "Institute", "Bureau" or "Office", and
are left out unless `organizations = TRUE`.

**Groups** (`by`):

- `"country"`: the country of birth, the last part of `birthplace`.
  England, Scotland and Wales count as "UK". Countries with fewer than
  `min_n` authors are pooled as "Other".

- `"region"`: "Europe", "N. America" or "Other", from the country of
  birth.

- `"subject"` or `"aspect"`: the subject or aspect of the author's
  milestones; for an author with milestones of several, the most common
  (ties go to the first level).

- The name of another column of `x`, a vector with one value per author,
  or a named list of vectors of author ids (`aid`).

Authors with no group (e.g. no birthplace, for `by = "country"`) are
left out.

## See also

[`authors()`](https://friendly.github.io/milestoneR/reference/authors.md),
[`milestone_dates()`](https://friendly.github.io/milestoneR/reference/milestone_dates.md)

Other milestone plots:
[`geom_epochs()`](https://friendly.github.io/milestoneR/reference/geom_epochs.md),
[`milestone_dates()`](https://friendly.github.io/milestoneR/reference/milestone_dates.md),
[`milestone_density()`](https://friendly.github.io/milestoneR/reference/milestone_density.md),
[`milestone_region()`](https://friendly.github.io/milestoneR/reference/milestone_region.md),
[`plot_author()`](https://friendly.github.io/milestoneR/reference/plot_author.md),
[`plot_milestone()`](https://friendly.github.io/milestoneR/reference/plot_milestone.md)

## Examples

``` r
a <- author_dates()
head(a[, c("name", "birth", "death", "lifespan", "first")])
#>                     name birth death lifespan first
#> 1       Abbott, Edwin A.  1838  1926 87.80835  1884
#> 2   Achenwall, Gottfried  1719  1772 52.53114  1748
#> 3       Aiken, Howard H.  1900  1973 73.00000  1944
#> 4 Anaximander of Miletus  -610  -546 64.00000  -550
#> 5        Anderson, Edgar  1897  1969 72.00000  1928
#> 6      Andrews, David F.    NA    NA       NA  1972
summary(a$lifespan)
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max.     NAs 
#>   27.71   63.15   73.98   71.93   82.61  103.01      62 

# age at first milestone
summary(a$first - a$birth)
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max.     NAs 
#>    1.00   31.00   40.00   40.34   47.00   82.00      56 

# by country of birth
table(author_dates(by = "country")$group)
#> 
#>          UK         USA      France     Germany       Italy Netherlands 
#>          46          39          37          28          10           6 
#>     Belgium       Other 
#>           5          35 
```
