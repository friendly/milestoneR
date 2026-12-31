# Export the Milestones database to YAML files

Writes the Milestones Project data to a folder of plain-text YAML files:
one file per milestone, plus shared files for authors, references and
the controlled vocabularies (aspects, subjects, keywords). The files are
meant to be the editable, version-controlled source of the data.
[`read_milestones_yaml()`](https://friendly.github.io/milestoneR/reference/read_milestones_yaml.md)
reads them back into the package's tables.

## Usage

``` r
export_milestones_yaml(dir, overwrite = FALSE, quiet = FALSE)
```

## Arguments

- dir:

  Folder to write into. It is created if needed.

- overwrite:

  Logical. If `FALSE` (the default), stop if `dir` already contains
  milestone files. If `TRUE`, replace them, and remove any milestone
  files in `<dir>/milestones/` that are not part of this export (e.g.
  the file of a milestone whose slug has changed), so that the folder
  holds exactly the current milestones.

- quiet:

  Logical. If `TRUE`, don't report what was written.

## Value

The paths of the files written, invisibly.

## Details

The layout is:

    <dir>/
      milestones/<slug>.yaml   one per milestone, e.g. 1786Playfair.yaml (characters other
                               than letters, digits, `_`, `.`, `-` are dropped from the name)
      authors.yaml             all authors, keyed by "Family, Given"
      references.yaml          all references, keyed by BibTeX key
      vocabulary.yaml          aspect, subject and keyword names, with their ids

Within a milestone file, authors, references, keywords, aspects and
subjects are given by name or key, not by integer id. Database ids
(`mid`, `aid`, `rid`) are kept as `id:` fields so the tables can be
rebuilt exactly. New items can leave them out.

Some cleaning is applied on export:

- Text fields have `\r\n` converted to `\n` and trailing white space
  removed. Values that are then empty become missing and are omitted.

- Author family names come from the cleaned `lnames` column (no HTML
  entities).

- Duplicate rows in the link tables are dropped, as are links to authors
  not in the author table (in the database, `aid` 1 is "Unknown"). A
  milestone without `authors:` has unknown author(s).

- A duplicated `bibtexkey` gets the suffix `-<rid>` to make the key
  unique, and the original value is kept in a `bibtexkey` field.

- `add_date` and `modified_date` (`m/d/yy` in the database) are written
  as ISO dates. The MySQL "zero date" `0000-00-00` is treated as
  missing.

- Image URLs under `http://datavis.ca/milestones/uploads/images/` are
  written as a `file:` path relative to that folder.

## See also

[`read_milestones_yaml()`](https://friendly.github.io/milestoneR/reference/read_milestones_yaml.md)

## Examples

``` r
dir <- file.path(tempdir(), "milestones-yaml")
export_milestones_yaml(dir, overwrite = TRUE)
#> Wrote 296 milestone files to C:\Users\friendly\AppData\Local\Temp\RtmpSCxvRQ/milestones-yaml/milestones
#>   and authors.yaml (269), references.yaml (353), vocabulary.yaml to C:\Users\friendly\AppData\Local\Temp\RtmpSCxvRQ/milestones-yaml
list.files(dir, recursive = TRUE)[1:5]
#> [1] "authors.yaml"                   "milestones/100BCUnknown.yaml"  
#> [3] "milestones/105Lun.yaml"         "milestones/11710BCUtrilla.yaml"
#> [5] "milestones/1280Llull.yaml"     
cat(readLines(file.path(dir, "milestones", "1786Playfair.yaml")), sep = "\n")
#> slug: 1786Playfair
#> id: 80
#> date: 1786
#> tag: Bar chart, line graph invented
#> description: Bar chart, line graphs of economic data
#> location: London, England, UK
#> aspect: Statistics & Graphics
#> subject: Human
#> keywords:
#>   - line graph
#>   - bar chart
#> authors:
#>   - Playfair, William
#> references:
#>   - Playfair:1786
#> media:
#>   - type: link
#>     url: http://www.docstoc.com/docs/2167615/Graphical-Presentation-of-Longitudinal-Data
#>     title: 'Playfair line graph: chart of national debt'
#>   - type: image
#>     file: playfair-wheat1.gif
#>     title: 'Playfair bar/line chart: price of wheat and wages'
#>   - type: image
#>     file: icons/isis/fg4-t.gif
#>     title: 'Playfair line graph: chart of national debt'
#>   - type: image
#>     file: icons/playfair1.gif
#>     title: 'Playfair bar/line chart: price of wheat and wages'
#> status: published
#> added: 2008-07-17
#> modified: 2009-07-08
```
