# Retrieve the `milestone2subject` table from the milestones database

The `milestone2subject` table links milestones to their subject
classifications.

## Usage

``` r
milestone2subject()
```

## Format

A data frame. See `milestone2subject()` for details.

## Value

Returns a tibble of the `milestone2subject` table

## Details

The fields in the `milestone2subject` table are:

- `mid`:

  milestone id, a numeric vector

- `sid`:

  subject id, a numeric vector

- `subject`:

  subject name, a character vector

This table links milestones to subjects. The `subject` field is included
for convenience (joined from the
[`subject()`](https://friendly.github.io/milestoneR/reference/subject.md)
table).

## See also

[`subject()`](https://friendly.github.io/milestoneR/reference/subject.md),
[`milestone()`](https://friendly.github.io/milestoneR/reference/milestone.md)

## Examples

``` r
if (FALSE) { # \dontrun{
# Get milestone-subject links
m2s <- milestone2subject()
} # }
```
