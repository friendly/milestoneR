# Retrieve the `milestone2reference` table from the milestones database

The `milestone2reference` table links milestones to their references.

## Usage

``` r
milestone2reference()
```

## Format

A data frame. See `milestone2reference()` for details.

## Value

Returns a tibble of the `milestone2reference` table

## Details

The fields in the `milestone2reference` table are:

- `mid`:

  milestone id, a numeric vector

- `rid`:

  reference id, a numeric vector

This table links milestones to references. Use with
[`reference()`](https://friendly.github.io/milestoneR/reference/reference.md)
to get reference information.

## See also

[`reference()`](https://friendly.github.io/milestoneR/reference/reference.md),
[`milestone()`](https://friendly.github.io/milestoneR/reference/milestone.md)

## Examples

``` r
if (FALSE) { # \dontrun{
# Get milestone-reference links
m2r <- milestone2reference()
} # }
```
