# Search milestones by text pattern

Search for milestones matching a text pattern (regular expression)
across specified fields in the milestone table.

## Usage

``` r
search_milestones(
  pattern,
  fields = c("description", "tag", "note"),
  output = c("mid", "print", "data"),
  ignore.case = TRUE,
  ...
)
```

## Arguments

- pattern:

  Character string or regular expression to search for

- fields:

  Character vector of field names to search. Default is c("description",
  "tag", "note"). Other searchable fields include: "slug", "date_from",
  "date_to", "location", "extra".

- output:

  Output format: "mid" returns a numeric vector of milestone IDs,
  "print" prints formatted milestones and returns them invisibly, "data"
  returns the matching milestone data frame rows. Default is "mid".

- ignore.case:

  Logical; if TRUE (default), case is ignored during matching

- ...:

  Additional arguments passed to
  [`print_milestone()`](https://friendly.github.io/milestoneR/reference/print_milestone.md)
  when output = "print"

## Value

Depends on `output`:

- "mid": Numeric vector of matching milestone IDs

- "print": Character vector of formatted milestones (invisibly), with
  formatted output printed to console

- "data": Data frame of matching milestone rows, of class
  [`milestones`](https://friendly.github.io/milestoneR/reference/milestones.md)

## Details

The function searches for the pattern across all specified fields using
regular expression matching. A milestone is included in the results if
the pattern matches in ANY of the specified fields (OR logic).

The `pattern` argument accepts regular expressions, allowing for
flexible searching:

- Simple text: "contour" finds "contour map", "contours", etc.

- Multiple terms: "chart\|graph" finds either term

- Word boundaries: "\\bmap\\b" finds "map" but not "bitmap"

- Case patterns: "\[Cc\]artograph" finds "cartograph" or "Cartograph"

## Examples

``` r
# Find milestones mentioning "statistical"
search_milestones("statistical")
#>  [1]  36  38  55  76  99 123 124 127 128 133 139 140 144 145 152 157 160 165 168
#> [20] 176 179 180 181 184 186 190 193 194 198 199 200 201 208 210 211 218 223 228
#> [39] 233 241 245 247 259 262 264 268 282 290 299 301

# Search in specific fields
search_milestones("Halley", fields = c("description", "note"))
#> No milestones found matching pattern: Halley
#> numeric(0)

# Use regex to find chart OR graph
search_milestones("chart|graph", fields = "description")
#>   [1]   6   9  12  13  14  15  29  35  37  43  44  45  46  48  49  56  57  58
#>  [19]  61  69  70  72  75  76  77  78  80  82  83  85  87  88  89  90  92  93
#>  [37]  95 100 102 104 106 107 108 111 114 116 118 119 120 124 127 128 129 130
#>  [55] 131 135 138 139 140 142 143 147 152 153 154 156 157 159 161 165 168 169
#>  [73] 173 176 179 180 181 184 185 186 187 188 189 191 192 193 194 196 198 199
#>  [91] 200 201 204 205 210 211 218 221 222 223 224 228 232 233 236 237 241 243
#> [109] 245 247 248 254 256 259 260 261 262 264 272 274 275 276 279 282 284 285
#> [127] 292 299 301 303

# Get and print formatted results
search_milestones("contour", output = "print")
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
#> [1752] Contour map
#> Authors: Phillippe Buache
#> 
#> Contour map
#> 
#> Location: France
#> Keywords: contour map
#> Subjects: Physical
#> Aspects: Cartography
#> 
#> Media:
#>   - [image] Buache's 1770 Carte physique ou Geographie naturelle de la France
#>   - [image] Buache contour map icon
#> 
#> References:
#>   - Buache, Phillippe. (1752). "Essai De Géographie Physique". _Mémoires de L'Académie Royale des Sciences_. pp. 399-416. [Loc{BNF: Ge.FF-8816-8822}] 
#> 
#> [1795] Proto-nomogram
#> Authors: Louis Ézéchiel Pouchet
#> 
#> Multi-number graphical calculation (proto-nomogram: contours applied to multiplication table, later rectified by Lalanne [1846])
#> 
#> Location: Rouen, France
#> Keywords: contour, nomogram, table!multiplication
#> Subjects: Mathematical
#> Aspects: Statistics & Graphics
#> 
#> Media:
#>   - [link] Pouchet's chart of the multiplication table
#>   - [image] Pouchet chart icon
#> 
#> References:
#>   - Pouchet, Louis 'Ezéchiel. (1795). "Arithmétique Linéaire". In: _Echelle Graphique des Nouveaux Poids, Mesures et Monnaies de la République Française_. Rouen: Seyer. [(Appendix)] 
#> 
#> [1843] Contour map of 3D table
#> Authors: Léon Lalanne
#> 
#> Contour map of a 3D table, temperature x hour x month (published in 1845)
#> 
#> Location: France
#> Keywords: contour map, map!contour, table!contour map
#> Subjects: Physical
#> Aspects: Statistics & Graphics
#> 
#> Media:
#>   - [image] Lalanne contour diagram
#>   - [image] Lalanne contour diagram
#>   - [link] Lalanne biography
#> 
#> References:
#>   - Lalanne, Léon. (1845). "Appendice Sur La Representation Graphique Des Tableaux Météorologiques Et Des Lois Naturelles En Général". In: _Cours Complet de Météorologie_. (Ed. L. F. Kaemtz). pp. 1-35. Paulin 
#> 
#> [1874] Statistical contour map
#> Authors: Louis-Léger Vauthier
#> 
#> Population contour map (population density shown by contours), the first statistical use of a contour map
#> 
#> Location: France
#> Keywords: contour map, population density
#> Subjects: Human
#> Aspects: Cartography
#> 
#> Media:
#>   - [image] Estuaire de la Seine en 1834
#>   - [image] Vauthier contour map
#>   - [image] Vauthier contour map
#>   - [image] Vauthier portrait
#>   - [link] Wikipedia: Louis-Léger Vauthier
#> 
#> References:
#>   - Vauthier, L. L. (1874). "Note sur une Carte Statistique Figurant La Répartition de la Population de {Paris}". 78. pp. 264-267 
#> 
#> [1885] Correlation
#> Authors: Francis Galton
#> 
#> Normal correlation surface and regression, the idea that in a bivariate normal distribution, contours of equal frequency formed concentric ellipses, with the regression line connecting points of vertical tangents
#> 
#> Location: England, UK
#> Keywords: correlation surface, regression
#> Subjects: Mathematical
#> Aspects: Statistics & Graphics
#> 
#> Media:
#>   - [image] Galton diagram of bivariate normal distribution
#>   - [image] Galton portrait
#>   - [link] Galton biography
#>   - [link] A comprehensive Galton web site, with many publications and images
#>   - [link] Karl Pearson's biography of Galton, online
#> 
#> References:
#>   - Galton, Francis. (1886). "Regression Towards Mediocrity in Hereditary Stature". _Journal of the Anthropological Institute_. 15. pp. 246-263 

# Get full data frame of matches
results <- search_milestones("visualization", output = "data")

# Search tags for specific terms
search_milestones("^1st", fields = "tag")
#>  [1]   2   3  24  28  34  38  41  42  45  49  51  53  75  76  86  93 100 105 113
#> [20] 125 170 173 213 226

# Case-sensitive search
search_milestones("Map", ignore.case = FALSE)
#> [1]   8 112 123 253 303
```
