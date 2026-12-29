# Get media items associated with milestone(s)

Retrieves media item information for one or more milestones from the
mediaitem table, which contains the mid field directly (no linking table
needed).

## Usage

``` r
get_milestone_media(mid)
```

## Arguments

- mid:

  A numeric vector of milestone IDs

## Value

A data frame with columns from the mediaitem table, including mid, miid,
type, url, title, caption, source, and type2

## Examples

``` r
# Get media items for a single milestone
get_milestone_media(53)
#> # A tibble: 4 × 8
#>    miid type  url                               title caption source   mid type2
#>   <dbl> <chr> <chr>                             <chr> <chr>   <lgl>  <dbl> <chr>
#> 1  1339 link  http://www.nmm.ac.uk/collections… Nati… NA      NA        53 link 
#> 2  1340 image http://datavis.ca/milestones/upl… Hall… NA      NA        53 image
#> 3  1341 link  http://galileo.rice.edu/Catalog/… Hall… NA      NA        53 link 
#> 4  1342 link  http://gsc.nrcan.gc.ca/geomag/nm… Geom… The co… NA        53 link 

# Get media items for multiple milestones
get_milestone_media(c(53, 54, 55))
#> # A tibble: 10 × 8
#>     miid type  url                              title caption source   mid type2
#>    <dbl> <chr> <chr>                            <chr> <chr>   <lgl>  <dbl> <chr>
#>  1  1339 link  http://www.nmm.ac.uk/collection… Nati… NA      NA        53 link 
#>  2  1340 image http://datavis.ca/milestones/up… Hall… NA      NA        53 image
#>  3  1341 link  http://galileo.rice.edu/Catalog… Hall… NA      NA        53 link 
#>  4  1342 link  http://gsc.nrcan.gc.ca/geomag/n… Geom… The co… NA        53 link 
#>  5  1068 link  http://www.artnet.com/library/0… Le B… NA      NA        54 link 
#>  6  1069 link  http://www.nature.com/nature/jo… Orig… NA      NA        54 link 
#>  7  1070 link  http://www.wmich.edu/ppse/color/ Colo… NA      NA        54 link 
#>  8    50 image http://datavis.ca/milestones/up… Grap… NA      NA        55 image
#>  9   312 image http://datavis.ca/milestones/up… Arbu… NA      NA        55 image
#> 10   502 link  http://www-groups.dcs.st-and.ac… Arbu… NA      NA        55 link 
```
