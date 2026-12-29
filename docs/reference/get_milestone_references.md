# Get references associated with milestone(s)

Retrieves reference information for one or more milestones by joining
the milestone2reference linking table with the reference table.

## Usage

``` r
get_milestone_references(mid)
```

## Arguments

- mid:

  A numeric vector of milestone IDs

## Value

A data frame with columns from both milestone2reference and reference
tables, including mid, rid, and all reference fields (author, title,
year, etc.)

## Examples

``` r
# Get references for a single milestone
get_milestone_references(53)
#>   rid mid extra    type         author
#> 1 290  53  <NA> article Halley, Edmund
#> 2 458  53  <NA>    book           <NA>
#>                                                                                                            title
#> 1 The Description and Uses of a New, and Correct Sea-Chart of the Whole World, Shewing Variations of the Compass
#> 2                                                 The Three Voyages of Edmond Halley in the Paramore 1698 - 1701
#>   journal month year volume number pages       publisher address
#> 1    <NA>  <NA> 1701   <NA>   <NA>  <NA>          Author  London
#> 2    <NA>  <NA> 1981   <NA>   <NA>  <NA> Hakluyt Society  London
#>              editor
#> 1              <NA>
#> 2 Thrower, N. J. W.
#>                                                        booktitle    bibtexkey
#> 1                                                           <NA>  Halley:1701
#> 2 The Three Voyages of Edmond Halley in the Paramore 1698 - 1701 Thrower:1981
#>   abstract                             note
#> 1     <NA>                             <NA>
#> 2     <NA> 2nd series, vol 156-157 (2 vols)

# Get references for multiple milestones
get_milestone_references(c(53, 54, 55))
#>   rid mid extra    type          author
#> 1 290  53  <NA> article  Halley, Edmund
#> 2 458  53  <NA>    book            <NA>
#> 3 483  55  <NA> article Bellhouse, D. R
#> 4 542  55  <NA> article Arbuthnot, John
#>                                                                                                            title
#> 1 The Description and Uses of a New, and Correct Sea-Chart of the Whole World, Shewing Variations of the Compass
#> 2                                                 The Three Voyages of Edmond Halley in the Paramore 1698 - 1701
#> 3                                                               A manuscript on chance written by John Arbuthnot
#> 4     An argument for Devine Providence, taken from the constant Regularity observ'd in the Births of both Sexes
#>                            journal month year volume number   pages
#> 1                             <NA>  <NA> 1701   <NA>   <NA>    <NA>
#> 2                             <NA>  <NA> 1981   <NA>   <NA>    <NA>
#> 3 International Statistical Review  <NA> 1989     57      3 249-259
#> 4       Philosophical Transactions  <NA> 1710     27   <NA> 186-190
#>         publisher address            editor
#> 1          Author  London              <NA>
#> 2 Hakluyt Society  London Thrower, N. J. W.
#> 3            <NA>    <NA>              <NA>
#> 4            <NA>    <NA>              <NA>
#>                                                        booktitle      bibtexkey
#> 1                                                           <NA>    Halley:1701
#> 2 The Three Voyages of Edmond Halley in the Paramore 1698 - 1701   Thrower:1981
#> 3                                                           <NA> Bellhouse:1989
#> 4                                                           <NA> Arbuthnot:1710
#>   abstract                             note
#> 1     <NA>                             <NA>
#> 2     <NA> 2nd series, vol 156-157 (2 vols)
#> 3     <NA>                             <NA>
#> 4     <NA>                             <NA>
```
