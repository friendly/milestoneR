# Print milestone entries with enhanced CLI formatting

Format and print milestone entries from the milestones database using
the `cli` package for enhanced console output with clickable links,
better formatting, and visual structure.

## Usage

``` r
print_milestone_cli(
  ms,
  include = c("authors", "keywords", "subjects", "aspects", "media", "references"),
  show_images = TRUE
)
```

## Arguments

- ms:

  A data frame from the
  [`milestone()`](https://friendly.github.io/milestoneR/reference/milestone.md)
  table (one or more rows), or a numeric vector of milestone IDs (mid)
  to look up

- include:

  Character vector specifying which sections to include. Options:
  "authors", "keywords", "subjects", "aspects", "media", "references".
  Default is all sections.

- show_images:

  Logical; if TRUE, show image information in output. Default is TRUE.

## Value

NULL (invisibly). The formatted milestone is printed to the console
using cli functions.

## Details

This is a convenience wrapper around
[`print_milestone()`](https://friendly.github.io/milestoneR/reference/print_milestone.md)
with `result = "cli"`. You can also call
`print_milestone(ms, result = "cli")` directly.

This function uses the `cli` package to create enhanced console output
with:

- Clickable hyperlinks for media items and references

- Better visual structure with headers and lists

- Color and formatting for improved readability

If multiple milestones are provided (either as multiple rows or multiple
IDs), each milestone is printed separately with visual separation.

## See also

[`print_milestone()`](https://friendly.github.io/milestoneR/reference/print_milestone.md)
for the main print function with multiple output formats

## Examples

``` r
# Print a single milestone
print_milestone_cli(53)
#> 
#> ── [1701] 1st contour map? ─────────────────────────────────────────────────────
#> Authors: Edmond Halley
#> 
#> Contour maps showing curves of equal value (an isogonic map, lines of equal
#> magnetic declination for the world, possibly the first contour map of a
#> data-based variable)
#> 
#> Location: London, England, UK
#> Keywords: contour map, isogonic
#> Subjects: Physical
#> Aspects: Statistics & Graphics
#> 
#> 
#> ── Media ──
#> 
#> • National maritime museum, Halley magnetic chart
#> (<http://www.nmm.ac.uk/collections/explore/object.cfm?ID=G201%3A1%2F1>) [link]
#> • Halley isogonic map
#> (<http://datavis.ca/milestones/uploads/images/palsky/halley-map.jpg>) [image]
#> • Halley biography (<http://galileo.rice.edu/Catalog/NewFiles/halley.html>)
#> [link]
#> • Geomagnetism: early concept of the North Magnetic Pole
#> (<http://gsc.nrcan.gc.ca/geomag/nmp/early_nmp_e.php>) [link] - The concept of
#> the North Magnetic Pole arose from the desire of early European navigators to
#> explain the directional properties of the compass. Chines used compass at least
#> as early as the 1st century and it was imported to Europe in the 12th century.
#> 
#> 
#> ── References ──
#> 
#>   • Halley, Edmund. (1701). "The Description and Uses of a New, and Correct
#>   Sea-Chart of the Whole World, Shewing Variations of the Compass". London:
#>   Author
#>   • Thrower, N. J. W. (Ed.). (1981). The Three Voyages of Edmond Halley in the
#>   Paramore 1698 - 1701. London: Hakluyt Society. [2nd series, vol 156-157 (2
#>   vols)]

# Print multiple milestones
print_milestone_cli(c(53, 54, 55))
#> 
#> ── [1701] 1st contour map? ─────────────────────────────────────────────────────
#> Authors: Edmond Halley
#> 
#> Contour maps showing curves of equal value (an isogonic map, lines of equal
#> magnetic declination for the world, possibly the first contour map of a
#> data-based variable)
#> 
#> Location: London, England, UK
#> Keywords: contour map, isogonic
#> Subjects: Physical
#> Aspects: Statistics & Graphics
#> 
#> 
#> ── Media ──
#> 
#> • National maritime museum, Halley magnetic chart
#> (<http://www.nmm.ac.uk/collections/explore/object.cfm?ID=G201%3A1%2F1>) [link]
#> • Halley isogonic map
#> (<http://datavis.ca/milestones/uploads/images/palsky/halley-map.jpg>) [image]
#> • Halley biography (<http://galileo.rice.edu/Catalog/NewFiles/halley.html>)
#> [link]
#> • Geomagnetism: early concept of the North Magnetic Pole
#> (<http://gsc.nrcan.gc.ca/geomag/nmp/early_nmp_e.php>) [link] - The concept of
#> the North Magnetic Pole arose from the desire of early European navigators to
#> explain the directional properties of the compass. Chines used compass at least
#> as early as the 1st century and it was imported to Europe in the 12th century.
#> 
#> 
#> ── References ──
#> 
#>   • Halley, Edmund. (1701). "The Description and Uses of a New, and Correct
#>   Sea-Chart of the Whole World, Shewing Variations of the Compass". London:
#>   Author
#>   • Thrower, N. J. W. (Ed.). (1981). The Three Voyages of Edmond Halley in the
#>   Paramore 1698 - 1701. London: Hakluyt Society. [2nd series, vol 156-157 (2
#>   vols)]
#> ────────────────────────────────────────────────────────────────────────────────
#> 
#> ── [1710] Three-color printing ─────────────────────────────────────────────────
#> Authors: Jacob Cristoph Le Blon
#> 
#> Invention of three-color printing
#> 
#> Location: Amsterdam, Netherlands
#> Keywords: printing!three-color
#> Subjects: Other
#> Aspects: Technology
#> 
#> 
#> ── Media ──
#> 
#> • Le Blon biography (<http://www.artnet.com/library/04/0498/T049838.asp>)
#> [link]
#> • Origins of the art of colour reproduction
#> (<http://www.nature.com/nature/journal/v407/n6807/full/407946a0.html>) [link]
#> • Color reproduction (<http://www.wmich.edu/ppse/color/>) [link]
#> ────────────────────────────────────────────────────────────────────────────────
#> 
#> ── [1711] Statistical significance ─────────────────────────────────────────────
#> Authors: John Arbuthnot
#> 
#> First test of statistical significance based on deviation between observed data
#> and a null hypothesis (used to show that the guiding hand of a devine being
#> could be discerned in the nearly constant ratio of male to female births in
#> London over 1629--1710)
#> 
#> Location: England, UK
#> Keywords: significance test
#> Subjects: Physical
#> Aspects: Statistics & Graphics
#> 
#> 
#> ── Media ──
#> 
#> • Graph of the sex ratio from 1620--1710
#> (<http://datavis.ca/milestones/uploads/images/arbuthnot11.gif>) [image]
#> • Arbuthnot portrait
#> (<http://datavis.ca/milestones/uploads/images/portraits/arbuthnot.jpg>) [image]
#> • Arbuthnot biography
#> (<http://www-groups.dcs.st-and.ac.uk/~history/Mathematicians/Arbuthnot.html>)
#> [link]
#> 
#> 
#> ── References ──
#> 
#>   • Bellhouse, D. R. (1989). "A manuscript on chance written by John
#>   Arbuthnot". International Statistical Review. 57(3). pp. 249-259
#>   • Arbuthnot, John. (1710). "An argument for Devine Providence, taken from the
#>   constant Regularity observ'd in the Births of both Sexes". Philosophical
#>   Transactions. 27. pp. 186-190

# Print with only selected sections
print_milestone_cli(53, include = c("authors", "references"))
#> 
#> ── [1701] 1st contour map? ─────────────────────────────────────────────────────
#> Authors: Edmond Halley
#> 
#> Contour maps showing curves of equal value (an isogonic map, lines of equal
#> magnetic declination for the world, possibly the first contour map of a
#> data-based variable)
#> 
#> Location: London, England, UK
#> 
#> 
#> ── References ──
#> 
#> • Halley, Edmund. (1701). "The Description and Uses of a New, and Correct
#> Sea-Chart of the Whole World, Shewing Variations of the Compass". London:
#> Author
#> • Thrower, N. J. W. (Ed.). (1981). The Three Voyages of Edmond Halley in the
#> Paramore 1698 - 1701. London: Hakluyt Society. [2nd series, vol 156-157 (2
#> vols)]

# Equivalent using print_milestone directly
print_milestone(53, result = "cli")
#> 
#> ── [1701] 1st contour map? ─────────────────────────────────────────────────────
#> Authors: Edmond Halley
#> 
#> Contour maps showing curves of equal value (an isogonic map, lines of equal
#> magnetic declination for the world, possibly the first contour map of a
#> data-based variable)
#> 
#> Location: London, England, UK
#> Keywords: contour map, isogonic
#> Subjects: Physical
#> Aspects: Statistics & Graphics
#> 
#> 
#> ── Media ──
#> 
#> • National maritime museum, Halley magnetic chart
#> (<http://www.nmm.ac.uk/collections/explore/object.cfm?ID=G201%3A1%2F1>) [link]
#> • Halley isogonic map
#> (<http://datavis.ca/milestones/uploads/images/palsky/halley-map.jpg>) [image]
#> • Halley biography (<http://galileo.rice.edu/Catalog/NewFiles/halley.html>)
#> [link]
#> • Geomagnetism: early concept of the North Magnetic Pole
#> (<http://gsc.nrcan.gc.ca/geomag/nmp/early_nmp_e.php>) [link] - The concept of
#> the North Magnetic Pole arose from the desire of early European navigators to
#> explain the directional properties of the compass. Chines used compass at least
#> as early as the 1st century and it was imported to Europe in the 12th century.
#> 
#> 
#> ── References ──
#> 
#>   • Halley, Edmund. (1701). "The Description and Uses of a New, and Correct
#>   Sea-Chart of the Whole World, Shewing Variations of the Compass". London:
#>   Author
#>   • Thrower, N. J. W. (Ed.). (1981). The Three Voyages of Edmond Halley in the
#>   Paramore 1698 - 1701. London: Hakluyt Society. [2nd series, vol 156-157 (2
#>   vols)]
```
