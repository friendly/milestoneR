# Subject classification data from the Milestones Project

Retrieve the `subject` table containing subject classifications that
indicate the substantive context of milestone events.

## Usage

``` r
subject()
```

## Format

A data frame. See `subject()` for details.

## Source

The database of the Milestones Project (website:
`https://www.datavis.ca/milestones/`). See Friendly, Sigal &
Harnanansingh (2015),
<https://friendly.github.io/papers/MilestonesProject.pdf>.

## Value

A data frame with 4 rows and 2 variables:

- sid:

  subject id, a numeric vector

- name:

  subject name (Physical, Mathematical, Human, Other), a character
  vector

## Details

The subject classification indicates the substantive context of the
milestone event. Use
[`milestone2subject()`](https://friendly.github.io/milestoneR/reference/milestone2subject.md)
to link milestones to their subjects.

## See also

[`milestone2subject()`](https://friendly.github.io/milestoneR/reference/milestone2subject.md)

## Examples

``` r
if (FALSE) { # \dontrun{
# Get all subjects
subj <- subject()
} # }
```
