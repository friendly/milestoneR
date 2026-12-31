# Print milestone entries in various formats

Format and print milestone entries from the milestones database as text,
HTML, markdown, or enhanced CLI output, including all associated
information (authors, references, keywords, subjects, aspects, media).

## Usage

``` r
print_milestone(
  ms,
  result = c("text", "html", "md", "markdown", "cli"),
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

- result:

  Output format: "text" for plain text (default), "html" for HTML
  formatted output, "md"/"markdown" for markdown format, or "cli" for
  enhanced console output with clickable links

- include:

  Character vector specifying which sections to include. Options:
  "authors", "keywords", "subjects", "aspects", "media", "references".
  Default is all sections.

- show_images:

  Logical; if TRUE, show image information in output. Default is TRUE.
  For text format, shows filenames only.

## Value

For "text", "html", and "md" formats: a character vector with the
formatted milestone entries (invisibly). For "cli" format: NULL
(invisibly). The formatted entries are printed to the console in all
cases.

## Details

The function formats milestones following the structure of the
datavis.ca/milestones website, including header information (date,
authors, tag), description, and optional sections for keywords,
subjects, aspects, media items, and references.

If multiple milestones are provided (either as multiple rows or multiple
IDs), each milestone is printed separately with a blank line (or visual
separator for CLI).

The "cli" format uses the `cli` package to provide enhanced console
output with clickable hyperlinks, better visual structure, and improved
formatting.

## Examples

``` r
# Get milestones and print one
ms <- milestone()
print_milestone(ms[1, ])
#> [-6200] Oldest known map?
#> 
#> The oldest known map? (There are several claimants for this honor.)
#> 
#> Location: Museum at Konya, Turkey
#> Keywords: map
#> Subjects: Physical
#> Aspects: Cartography
#> 
#> Media:
#>   - [image] Konya town map
#>   - [link] Town map, with an errupting volcano (Hasan Daö?) and the Konya plain
#>   - [link] An extended description of the most ancient maps 

# Print by milestone ID
print_milestone(53)
#> [1701] 1st contour map?
#> Authors: Edmond Halley
#> 
#> Contour maps showing curves of equal value (an isogonic map, lines of equal magnetic declination for the world, possibly the first contour map of a data-based variable)
#> 
#> Location: London, England, UK
#> Keywords: contour map, isogonic
#> Subjects: Physical
#> Aspects: Statistics & Graphics
#> 
#> Media:
#>   - [link] National maritime museum, Halley magnetic chart
#>   - [image] Halley isogonic map
#>   - [link] Halley biography
#>   - [link] Geomagnetism: early concept of the North Magnetic Pole - The concept of the North Magnetic Pole arose from the desire of early European navigators to explain the directional properties of the compass. Chines used compass at least as early as the 1st century and it was imported to Europe in the 12th century.
#> 
#> References:
#>   - Halley, Edmund. (1701). "The Description and Uses of a New, and Correct Sea-Chart of the Whole World, Shewing Variations of the Compass". London: Author
#>   - Thrower, N. J. W. (Ed.). (1981). _The Three Voyages of Edmond Halley in the Paramore 1698 - 1701_. London: Hakluyt Society. [2nd series, vol 156-157 (2 vols)] 

# Print multiple milestones
print_milestone(c(53, 54, 55))
#> [1701] 1st contour map?
#> Authors: Edmond Halley
#> 
#> Contour maps showing curves of equal value (an isogonic map, lines of equal magnetic declination for the world, possibly the first contour map of a data-based variable)
#> 
#> Location: London, England, UK
#> Keywords: contour map, isogonic
#> Subjects: Physical
#> Aspects: Statistics & Graphics
#> 
#> Media:
#>   - [link] National maritime museum, Halley magnetic chart
#>   - [image] Halley isogonic map
#>   - [link] Halley biography
#>   - [link] Geomagnetism: early concept of the North Magnetic Pole - The concept of the North Magnetic Pole arose from the desire of early European navigators to explain the directional properties of the compass. Chines used compass at least as early as the 1st century and it was imported to Europe in the 12th century.
#> 
#> References:
#>   - Halley, Edmund. (1701). "The Description and Uses of a New, and Correct Sea-Chart of the Whole World, Shewing Variations of the Compass". London: Author
#>   - Thrower, N. J. W. (Ed.). (1981). _The Three Voyages of Edmond Halley in the Paramore 1698 - 1701_. London: Hakluyt Society. [2nd series, vol 156-157 (2 vols)] 
#> 
#> [1710] Three-color printing
#> Authors: Jacob Cristoph Le Blon
#> 
#> Invention of three-color printing
#> 
#> Location: Amsterdam, Netherlands
#> Keywords: printing!three-color
#> Subjects: Other
#> Aspects: Technology
#> 
#> Media:
#>   - [link] Le Blon biography
#>   - [link] Origins of the art of colour reproduction
#>   - [link] Color reproduction 
#> 
#> [1711] Statistical significance
#> Authors: John Arbuthnot
#> 
#> First test of statistical significance based on deviation between observed data and a null hypothesis (used to show that the guiding hand of a devine being could be discerned in the nearly constant ratio of male to female births in London over 1629--1710)
#> 
#> Location: England, UK
#> Keywords: significance test
#> Subjects: Physical
#> Aspects: Statistics & Graphics
#> 
#> Media:
#>   - [image] Graph of the sex ratio from 1620--1710
#>   - [image] Arbuthnot portrait
#>   - [link] Arbuthnot biography
#> 
#> References:
#>   - Bellhouse, D. R. (1989). "A manuscript on chance written by John Arbuthnot". _International Statistical Review_. 57(3). pp. 249-259
#>   - Arbuthnot, John. (1710). "An argument for Devine Providence, taken from the constant Regularity observ'd in the Births of both Sexes". _Philosophical Transactions_. 27. pp. 186-190 

# Print as HTML
print_milestone(53, result = "html")
#> <div id="milestone-53">
#>   <div class="milestone-header">
#>     <span class="date">1701</span> <span class="authors">Edmond Halley</span> <span class="tag">1st contour map?</span>
#>   </div>
#>   <div class="milestone-detail">
#>     <p>Contour maps showing curves of equal value (an isogonic map, lines of equal magnetic declination for the world, possibly the first contour map of a data-based variable)</p>
#>     <p><strong>Location:</strong> London, England, UK</p>
#>     <p><strong>Keywords:</strong> contour map, isogonic</p>
#>     <p><strong>Subjects:</strong> Physical</p>
#>     <p><strong>Aspects:</strong> Statistics &amp; Graphics</p>
#>     <div class="media">
#>       <h3>Media</h3>
#>       <p><a href="http://www.nmm.ac.uk/collections/explore/object.cfm?ID=G201%3A1%2F1">National maritime museum, Halley magnetic chart</a>
#> </p>
#>       <p><a href="http://datavis.ca/milestones/uploads/images/palsky/halley-map.jpg">Halley isogonic map</a>
#> </p>
#>       <p><a href="http://galileo.rice.edu/Catalog/NewFiles/halley.html">Halley biography</a>
#> </p>
#>       <p><a href="http://gsc.nrcan.gc.ca/geomag/nmp/early_nmp_e.php">Geomagnetism: early concept of the North Magnetic Pole</a>
#>  - The concept of the North Magnetic Pole arose from the desire of early European navigators to explain the directional properties of the compass. Chines used compass at least as early as the 1st century and it was imported to Europe in the 12th century.
#> </p>
#>     </div>
#>     <div class="references">
#>       <p><strong>References:</strong></p>
#>       <ul>
#>         <li><strong>Halley, Edmund</strong>. (1701). "The Description and Uses of a New, and Correct Sea-Chart of the Whole World, Shewing Variations of the Compass". London: Author</li>
#>         <li><strong>Thrower, N. J. W. (Ed.)</strong>. (1981). <em>The Three Voyages of Edmond Halley in the Paramore 1698 - 1701</em>. London: Hakluyt Society. [2nd series, vol 156-157 (2 vols)]</li>
#>       </ul>
#>     </div>
#>   </div>
#> </div> 

# Print as markdown
print_milestone(53, result = "md")
#> ## [1701] 1st contour map?
#> **Authors:** Edmond Halley
#> 
#> Contour maps showing curves of equal value (an isogonic map, lines of equal magnetic declination for the world, possibly the first contour map of a data-based variable)
#> 
#> **Location:** London, England, UK
#> 
#> **Keywords:** contour map, isogonic
#> 
#> **Subjects:** Physical
#> 
#> **Aspects:** Statistics & Graphics
#> 
#> ### Media
#> - **National maritime museum, Halley magnetic chart**
#> - **Halley isogonic map**
#> - **Halley biography**
#> - **Geomagnetism: early concept of the North Magnetic Pole** - The concept of the North Magnetic Pole arose from the desire of early European navigators to explain the directional properties of the compass. Chines used compass at least as early as the 1st century and it was imported to Europe in the 12th century.
#> 
#> ### References
#> - **Halley, Edmund**. (1701). "The Description and Uses of a New, and Correct Sea-Chart of the Whole World, Shewing Variations of the Compass". London: Author
#> - **Thrower, N. J. W. (Ed.)**. (1981). *The Three Voyages of Edmond Halley in the Paramore 1698 - 1701*. London: Hakluyt Society. [2nd series, vol 156-157 (2 vols)] 

# Print with enhanced CLI formatting (clickable links)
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

# Print with only selected sections
print_milestone(53, include = c("authors", "references"))
#> [1701] 1st contour map?
#> Authors: Edmond Halley
#> 
#> Contour maps showing curves of equal value (an isogonic map, lines of equal magnetic declination for the world, possibly the first contour map of a data-based variable)
#> 
#> Location: London, England, UK
#> 
#> References:
#>   - Halley, Edmund. (1701). "The Description and Uses of a New, and Correct Sea-Chart of the Whole World, Shewing Variations of the Compass". London: Author
#>   - Thrower, N. J. W. (Ed.). (1981). _The Three Voyages of Edmond Halley in the Paramore 1698 - 1701_. London: Hakluyt Society. [2nd series, vol 156-157 (2 vols)] 
```
