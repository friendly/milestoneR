# A milestone's record, as an editor sees it

Gathers everything stored for one milestone: every field with its stored
value, the authors, references, keywords, aspects and subjects it links
to (by their keys, as in the YAML files), its media items, credit for
contributors, and a list of **flags** for problems worth fixing.
Printing it gives a compact view that fits one console screen.

## Usage

``` r
milestone_record(x, dir = NULL)

# S3 method for class 'milestone_record'
print(x, full = FALSE, ...)
```

## Arguments

- x:

  One milestone: its id (`mid`, a number) or its `slug` (a string, e.g.
  `"1786Playfair"`).

- dir:

  `NULL` (the default) to use the package data, or the folder of YAML
  files to read: the folder holding `milestones/`, `authors.yaml`,
  `references.yaml` and `vocabulary.yaml`.

- full:

  Logical. If `FALSE` (the default), long text is cut short and at most
  six media items are listed, so the record fits one screen; if `TRUE`,
  show everything.

- ...:

  Not used.

## Value

An object of class `"milestone_record"`: a list with elements `slug`,
`id`, `date` (one number, or two for a range), `date_label`, `tag`,
`description`, `location`, `aspect`, `subject`, `status`, `added`,
`modified` (ISO dates, as strings), `note`, `extra`, `authors`,
`keywords` (character vectors), `references` (a data frame with `key`
and `extra`), `media` (a data frame with `type`, `file`, `url`, `title`,
`caption`, `source`), `nomination`, `contributors` (a data frame with
`name`, `affiliation`, `github`, `role`), `flags` (a character vector,
empty if there are no problems) and `source` (`"package data"`, or the
path of the YAML file). Missing values are `NA`, or empty vectors and
data frames.

The [`print()`](https://rdrr.io/r/base/print.html) method shows it on
one screen, with long text cut short; use `print(x, full = TRUE)` to see
all of it.

## Details

This is the editor's view of a milestone. For the reader's view
(formatted text, references in full), use
[`print_milestone()`](https://friendly.github.io/milestoneR/reference/print_milestone.md).

The record can come from the package data (`dir = NULL`) or from a
folder of YAML files as written by
[`export_milestones_yaml()`](https://friendly.github.io/milestoneR/reference/export_milestones_yaml.md)
(`dir = "data-raw/yaml"` in a clone of the package's repository), so an
editor can see a file as it is now, before the package data are rebuilt.
From a YAML folder, only the milestone's own file and the shared files
(`authors.yaml`, `references.yaml`, `vocabulary.yaml`) are read, so a
problem in another milestone's file does not stop it, as it would stop
[`read_milestones_yaml()`](https://friendly.github.io/milestoneR/reference/read_milestones_yaml.md).

## Flags

A flag is added for each of these:

- no `tag`, `description` or `location`; a missing or unreadable `date`;

- no image among the media items (a link to a web page is not an image);

- no `added` or `modified` date, or one that can't be read as a date;

- a `status` other than `draft` or `published`;

- an author, reference, keyword, aspect or subject that is not in the
  shared files (or, in the package data, a link to an id that is not in
  its table);

- an HTML entity (`&eacute;`, `&#039;`) or LaTeX markup (`\emph{...}`,
  `` \`e ``) left in the text of the milestone, its media items, or the
  references it cites. Braces alone are not flagged: in BibTeX they keep
  capital letters, as in `{P}aris`;

- a quotation mark without a partner in the text of the milestone or its
  media items. A straight double quote opens or closes a quotation;
  ``` `` ``` and a curly left quote open one, `''` and a curly right
  quote close one. Mixed pairs are accepted, so `"Histories''` (common
  in the old database) is not flagged;

- a media item of type `link` with a `file:` path. In the database these
  links had the images folder put in front of their address by mistake;

- from a YAML folder, a file whose name does not match its `slug`.

## See also

[`print_milestone()`](https://friendly.github.io/milestoneR/reference/print_milestone.md)
for the reader's view;
[`read_milestones_yaml()`](https://friendly.github.io/milestoneR/reference/read_milestones_yaml.md)
to check a whole YAML folder.

## Examples

``` r
rec <- milestone_record("1786Playfair")
rec
#> -- 1786Playfair (id 80) --------------------------------------------------------
#> date         1786
#> tag          Bar chart, line graph invented
#> location     -
#> aspect       Statistics & Graphics
#> subject      Human
#> status       published, added 2008-07-17, modified 2009-07-08
#> description:
#>   Bar chart, line graphs of economic data
#> authors      Playfair, William
#> keywords     line graph; bar chart
#> references   Playfair:1786
#> media (4):
#>   1. link  http://www.docstoc.com/docs/2167615/Graphical-Presentation-of-Long...
#>   2. image playfair-wheat1.gif  "Playfair bar/line chart: price of wheat and ...
#>   3. image icons/isis/fg4-t.gif  "Playfair line graph: chart of national debt"
#>   4. image icons/playfair1.gif  "Playfair bar/line chart: price of wheat and ...
#> credit       -
#> flags (1):
#>   ! no location
#> -- from package data -----------------------------------------------------------
rec$flags
#> [1] "no location"

# by id
milestone_record(53)
#> -- 1701Halley (id 53) ----------------------------------------------------------
#> date         1701
#> tag          1st contour map?
#> location     -
#> aspect       Statistics & Graphics
#> subject      Physical
#> status       published, added 2008-07-17, modified 2009-11-10
#> description:
#>   Contour maps showing curves of equal value (an isogonic map, lines of equal
#>   magnetic declination for the world, possibly the first contour map of a
#>   data-based variable)
#> authors      Halley, Edmond
#> keywords     isogonic; contour map
#> references   Halley:1701; Thrower:1981
#> media (4):
#>   1. link  http://www.nmm.ac.uk/collections/explore/object.cfm?ID=G201%3A1%2F...
#>   2. image palsky/halley-map.jpg  "Halley isogonic map"
#>   3. link  http://galileo.rice.edu/Catalog/NewFiles/halley.html  "Halley biog...
#>   4. link  http://gsc.nrcan.gc.ca/geomag/nmp/early_nmp_e.php  "Geomagnetism: ...
#> credit       -
#> flags (1):
#>   ! no location
#> -- from package data -----------------------------------------------------------

# from a folder of YAML files, here exported to a temporary folder
dir <- file.path(tempdir(), "milestones-yaml")
export_milestones_yaml(dir, overwrite = TRUE)
#> Wrote 297 milestone files to C:\Users\friendly\AppData\Local\Temp\RtmpS68eNm/milestones-yaml/milestones
#>   and authors.yaml (269), references.yaml (353), vocabulary.yaml to C:\Users\friendly\AppData\Local\Temp\RtmpS68eNm/milestones-yaml
milestone_record("1786Playfair", dir = dir)
#> -- 1786Playfair (id 80) --------------------------------------------------------
#> date         1786
#> tag          Bar chart, line graph invented
#> location     -
#> aspect       Statistics & Graphics
#> subject      Human
#> status       published, added 2008-07-17, modified 2009-07-08
#> description:
#>   Bar chart, line graphs of economic data
#> authors      Playfair, William
#> keywords     line graph; bar chart
#> references   Playfair:1786
#> media (4):
#>   1. link  http://www.docstoc.com/docs/2167615/Graphical-Presentation-of-Long...
#>   2. image playfair-wheat1.gif  "Playfair bar/line chart: price of wheat and ...
#>   3. image icons/isis/fg4-t.gif  "Playfair line graph: chart of national debt"
#>   4. image icons/playfair1.gif  "Playfair bar/line chart: price of wheat and ...
#> credit       -
#> flags (1):
#>   ! no location
#> -- from C:\Users\friendly\AppData\Local\Temp\RtmpS68eNm/milestones-yaml/m...----
```
