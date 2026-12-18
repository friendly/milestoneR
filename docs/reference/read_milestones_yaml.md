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
if (FALSE) { # \dontrun{
dir <- file.path(tempdir(), "milestones-yaml")
export_milestones_yaml(dir, overwrite = TRUE)
tabs <- read_milestones_yaml(dir)
names(tabs)
head(tabs$milestone)
} # }
```
