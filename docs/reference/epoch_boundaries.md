# Extract Epoch Boundaries

Extracts the unique boundary years from an epoch definition. Useful for
adding vertical reference lines at epoch transitions.

## Usage

``` r
epoch_boundaries(epochs)
```

## Arguments

- epochs:

  An object of class `"milestone_epochs"` created by
  [`define_epochs`](https://friendly.github.io/milestoneR/reference/epochs.md).

## Value

A numeric vector of unique, sorted boundary years.

## See also

[`define_epochs()`](https://friendly.github.io/milestoneR/reference/epochs.md),
[`get_epoch()`](https://friendly.github.io/milestoneR/reference/get_epoch.md)

## Examples

``` r
epochs <- define_epochs()
boundaries <- epoch_boundaries(epochs)
print(boundaries)
#> [1] 1500 1600 1700 1800 1850 1900 1950 1975 2000
```
