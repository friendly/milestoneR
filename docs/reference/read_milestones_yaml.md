# Read Milestones YAML files into the package's data tables

Reads a folder written by
[`export_milestones_yaml()`](https://friendly.github.io/milestoneR/reference/export_milestones_yaml.md)
(and possibly edited since) and rebuilds the Milestones tables:
`milestone`, `author`, `reference`, `mediaitem`, `keyword`, `aspect`,
`subject` and the `milestone2*` link tables. They have the same columns
as the datasets in this package.

## Usage

``` r
read_milestones_yaml(dir)
```

## Arguments

- dir:

  Folder containing `milestones/`, `authors.yaml`, `references.yaml` and
  `vocabulary.yaml`.

  A milestone file may also give credit to the people who nominated or
  edited it, in `contributors:` (each with `name`, and optionally
  `affiliation`, `github` and `role`) and `nomination:` (the URL of the
  nomination issue). These are returned in an extra table,
  `contributor`, with one row per milestone and contributor. It has no
  counterpart among the package's datasets.

## Value

A named list of data frames: the 12 tables above, plus `contributor`
(columns `mid`, `slug`, `name`, `affiliation`, `github`, `role`,
`nomination`).

## Details

Authors, references, keywords, aspects and subjects named in a milestone
file must exist in `authors.yaml`, `references.yaml` and
`vocabulary.yaml`. Every problem found is reported in one error message.
Milestones, authors or references without an `id:` get the next free id.
Media item ids (`miid`) are assigned in order, so they are not stable
across edits.

## See also

[`export_milestones_yaml()`](https://friendly.github.io/milestoneR/reference/export_milestones_yaml.md)

## Examples

``` r
dir <- file.path(tempdir(), "milestones-yaml")
export_milestones_yaml(dir, overwrite = TRUE)
#> Wrote 296 milestone files to C:\Users\friendly\AppData\Local\Temp\RtmpIryBB7/milestones-yaml/milestones
#>   and authors.yaml (269), references.yaml (353), vocabulary.yaml to C:\Users\friendly\AppData\Local\Temp\RtmpIryBB7/milestones-yaml
tabs <- read_milestones_yaml(dir)
names(tabs)
#>  [1] "milestone"           "author"              "reference"          
#>  [4] "mediaitem"           "keyword"             "aspect"             
#>  [7] "subject"             "milestone2author"    "milestone2keyword"  
#> [10] "milestone2reference" "milestone2aspect"    "milestone2subject"  
#> [13] "contributor"        
head(tabs$milestone)
#>   mid              slug date_from_numeric date_from date_to_numeric    date_to
#> 1   1     6200BCUnknown             -6200     -6200           -6200 c. 6200 BC
#> 2   2      550BCMiletus              -550    550 BC            -550 ca. 550 BC
#> 3   3      335Peutinger               335       335             366        366
#> 4   4 240BCEratosthenes              -240      -240            -240     240 BC
#> 5   5    170BCparchment              -170    170 BC            -170     170 BC
#> 6   6   134BCHipparchus              -134      -134            -134     134 BC
#>                          tag
#> 1          Oldest known map?
#> 2             1st world map?
#> 3              1st route map
#> 4 Diameter of earth measured
#> 5     Invention of parchment
#> 6                 Star chart
#>                                                                                                                                                                                                                                                 description
#> 1                                                                                                                                                                                       The oldest known map? (There are several claimants for this honor.)
#> 2                                                                                                                                        The first world map? (No extant copies, but described in books II and IV of Herodotus' "Histories" (Robinson:1968)
#> 3 The first route map ("carte routière"), showing the whole of the Roman world, a map from Vienna, through Italy, to Carthage; painted on parchment, 34 cm. high, by 7 m. in length. (Named the table of Peutinger, after a 16th century German collector.)
#> 4                                                                                                                                                             Calculation of the diameter of the earth by measuring noontime shadows at sites 800 km. apart
#> 5                                                                                                                                           Invention of parchment. Parchment was superior to papyrus because it could be printed on both sides and folded.
#> 6                                                         Measurement of the year with great accuracy and building of the first comprehensive star chart with 850 stars and a luminosity, or brightness, scale; discovery of the precision of the equinoxes
#>                    location   add_date modified_date    status
#> 1   Museum at Konya, Turkey 2005-10-01    2008-10-01 published
#> 2                    Turkey 2007-02-01    2009-10-13 published
#> 3                    Europe 2007-02-01    2009-07-07 published
#> 4                     Libya 2007-02-01    2008-07-17 published
#> 5 Pergamon, Bergama, Turkey 2007-02-01    2009-11-09 published
#> 6                    Turkey 2007-02-01    2008-07-17 published
#>                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        note
#> 1                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      <NA>
#> 2                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      <NA>
#> 3 The whole of the Roman world is reproduced on this painted parchment 34 centimetres in height and almost 7 metres in length.   Although it is the most reproduced Roman chart, the Table of Peutinger does not make it possible to perceive the extent of the cartographic work undertaken by the Romans. Land conquerors, they had a utilitary vision of geography and their cartographic representations were related to the imperial conquests. Topographers accompanied the Roman armies in their campaigns in order to recognize the conquered grounds. Information collected was used for the military needs and the development of infrastructures such as the routes, but also to describe the routes. The table of Peutinger, named after the XVI century German collector to which it was offered, was a form of very widespread geographical description. If this chart does not bring topographic information, it gives indications of distances and size of the places, very practical information for the traveller.  The North-South distances are represented on a smaller scale than the East-West distances, thus making it possible to the traveller to unfold or unroll the section which corresponded to its course.
#> 4                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                Assuming the earth is a sphere, the measured angle between the sites is seven degrees and the circumference is about 50 times 800 km., or about 40,000 km.
#> 5                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      <NA>
#> 6                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                He seems to have been very impressed that either of two geometrically constructed hypotheses could 'save the appearance' of the path that a planet follows
#>   extra
#> 1  <NA>
#> 2  <NA>
#> 3  <NA>
#> 4  <NA>
#> 5  <NA>
#> 6  <NA>
```
