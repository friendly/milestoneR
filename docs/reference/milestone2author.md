# Retrieve the `milestone2author` table from the milestones database

The `milestone2author` table links milestones to their authors.

## Usage

``` r
milestone2author()
```

## Format

A data frame. See `milestone2author()` for details.

## Value

Returns a tibble of the `milestone2author` table

## Details

The fields in the `milestone2author` table are:

- `mid`:

  milestone id, a numeric vector

- `aid`:

  author id, a numeric vector

This table links milestones to authors. Use with
[`authors()`](https://friendly.github.io/milestoneR/reference/authors.md)
to get author information.

## See also

[`authors()`](https://friendly.github.io/milestoneR/reference/authors.md),
[`milestone()`](https://friendly.github.io/milestoneR/reference/milestone.md)

## Examples

``` r
if (FALSE) { # \dontrun{
# Get milestone-author links
m2a <- milestone2author()
} # }
```
