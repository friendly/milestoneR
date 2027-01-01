# milestoneR

Version 0.5.0.9000; documentation built for `pkgdown` 2026-12-31

## An R Companion to Milestones in the History of Data Visualization and Thematic Cartography

The *Milestones Project* (Friendly & Denis, 2001) is a collection of
nearly 300 important events in the history of data visualization, from
the earliest maps to modern interactive graphics, with their authors,
images, references and links. `milestoneR` is its companion in R: use it
to search the collection, read about each milestone, find historical
graphs, and explore and visualize this history yourself.

The project began as the [Milestones
website](https://www.datavis.ca/milestones/), which is offline while it
moves to a new home. It is described in [Friendly et
al. (2015)](https://friendly.github.io/papers/MilestonesProject.pdf);
earlier papers are Friendly (2005, 2008a).

The package has two main goals:

- To make the Milestones database, with its source images, external
  links and references, available in R and useful for further research.
  If you are a graphically-minded statistician, graphic designer or
  developer, you might want to find earlier antecedents of a new graphic
  method. Indeed, the very idea of the *Milestones Project* arose when I
  was working on mosaic displays ([Friendly,
  1994](https://doi.org/10.1080/01621459.1994.10476460)), and I was
  surprised to learn that one essential idea— frequency in a
  cross-classified table could be displayed as the area of nested
  rectangles— had been illustrated back in the late 1800s ([Friendly,
  2002](https://doi.org/10.1198/106186002317375631)).

- To explore ways to analyze and visualize this history, for example
  with categories for milestones events (`subject`, `aspect`) and
  various kinds of timelines.

  - [Visualizing
    Milestones](https://friendly.github.io/milestoneR/articles/visualizing-milestones.html)
    treats the history of data visualization as data, with density plots
    of milestones over time and by subject and aspect.
  - [Visualizing History: Details
    Matter](https://friendly.github.io/milestoneR/articles/details-matter.html)
    shows how the details of a plot (dots or densities, bandwidth,
    scaling, epochs) change what it says, and what plots of the authors’
    lives reveal.
  - [Themes in the History of Data
    Visualization](https://friendly.github.io/milestoneR/articles/themes.html)
    classifies the milestones by theme, and shows how the themes changed
    over time, with methods for categorical data.
  - [Exploring
    Interactivity](https://friendly.github.io/milestoneR/articles/exploring-interactivity.html)
    gives a first look at an interactive plot of the milestones.

This part is a work in progress. [Suggestions, comments and
issues](https://github.com/friendly/milestoneR/issues) are welcome!

### Not included here

No attempt is made here to replicate the interactive features of the
Milestones website. When it is back online, these include:

- overview pages for time periods, such as [“1700-1799: New graphic
  forms”](https://www.datavis.ca/milestones/index.php?group=1700s),
  [“1850-1899: Golden Age of data
  graphics”](https://www.datavis.ca/milestones/index.php?group=1850%2B),
  or [“1900-1949: Modern Dark
  Ages”](https://www.datavis.ca/milestones/index.php?group=1900%2B)
- A [Milestones calendar](https://www.datavis.ca/milestones-cal/),
  listing birthdays, death days and the days of significant events
  associated with individuals in the history of data visualization.
- A [keyword
  index](https://www.datavis.ca/milestones/index.php?page=keyword+index)
- [Related
  resources](https://www.datavis.ca/milestones/index.php?page=related)
- A search of the milestones, e.g. for
  [Playfair](https://www.datavis.ca/milestones/index.php?query=Playfair)
  (see
  [`vignette("finding-graphs")`](https://friendly.github.io/milestoneR/articles/finding-graphs.md)
  for how to do this in R)

### Dev Note

Version 0.5.0 was submitted to CRAN on 2026-12-29 and is awaiting manual
checks as a new (“newbie”) package. It replaces 0.4.2, which was not
accepted, and adds plots of the milestones and their authors
([`plot_milestone()`](https://friendly.github.io/milestoneR/reference/plot_milestone.md),
[`plot_author()`](https://friendly.github.io/milestoneR/reference/plot_author.md)),
tests, and a number of fixes to the data; see
[NEWS.md](https://github.com/friendly/milestoneR/blob/master/NEWS.md).

## Installation

This package is not yet on CRAN. You can install it from
[R-universe](https://friendly.r-universe.dev/milestoneR):

``` r

install.packages("milestoneR", repos = c("https://friendly.r-universe.dev", "https://cloud.r-project.org"))
```

or the development version from GitHub with:

``` r

remotes::install_github("friendly/milestoneR")
```

## Database schema

The milestones database was designed as a relational database
(implemented in MySQL). It consists of the tables shown in the figure
below.

The main table (`milestone`) contains information regarding each of the
items considered a milestone in the history of data visualization. These
are linked to other tables (e.g., `author`, `reference`, `mediaitem`) by
unique (primary) keys: `mid` is the key for a given milestones item.

Each milestones item is coarsely classified in two tables:

- `subject` indicates the substantive context of the milestones event,
  with categories “Physical”, “Mathematical”, “Human”, “Other”.

- `aspect` indicates the role this event played in the history of data
  visualization, with categories “Cartography”, “Statistics & Graphics”,
  “Technology”, “Other”.

In addition, there is a free-form `keyword` table listing keywords or
terms attached to milestones items.

Other supporting tables (e.g., `milestones2subject`, `milestone2aspect`)
provide for convenient lookups of descriptors of these milestones items
(subject, aspect, keyword) using the milestones id (`mid`) as the key.

![Milestones database schema](reference/figures/database-schema.png)

Milestones database schema

## Package Functions

The `milestoneR` package provides three main categories of functions:

### Data accessor functions

These functions retrieve the main tables from the package:

- [`milestone()`](https://friendly.github.io/milestoneR/reference/milestone.md) -
  Get the main milestone table (296 milestones)
- [`authors()`](https://friendly.github.io/milestoneR/reference/authors.md) -
  Get the author table (268 authors)
- [`reference()`](https://friendly.github.io/milestoneR/reference/reference.md) -
  Get the reference table (352 references)
- [`mediaitem()`](https://friendly.github.io/milestoneR/reference/mediaitem.md) -
  Get the media items table
- [`keyword()`](https://friendly.github.io/milestoneR/reference/keyword.md) -
  Get the keyword lookup table (335 keywords)
- [`subject()`](https://friendly.github.io/milestoneR/reference/subject.md) -
  Get the subject lookup table (4 subjects)
- [`aspect()`](https://friendly.github.io/milestoneR/reference/aspect.md) -
  Get the aspect lookup table (4 aspects)

Linking tables that connect milestones to other entities:

- [`milestone2author()`](https://friendly.github.io/milestoneR/reference/milestone2author.md) -
  Links milestones to authors
- [`milestone2reference()`](https://friendly.github.io/milestoneR/reference/milestone2reference.md) -
  Links milestones to references
- [`milestone2keyword()`](https://friendly.github.io/milestoneR/reference/milestone2keyword.md) -
  Links milestones to keywords (includes keyword names)
- [`milestone2subject()`](https://friendly.github.io/milestoneR/reference/milestone2subject.md) -
  Links milestones to subjects (includes subject names)
- [`milestone2aspect()`](https://friendly.github.io/milestoneR/reference/milestone2aspect.md) -
  Links milestones to aspects (includes aspect names)

### Helper functions for milestones

These functions retrieve related information for one or more milestones:

- `get_milestone_authors(mid)` - Get authors associated with
  milestone(s)
- `get_milestone_references(mid)` - Get references for milestone(s)
- `get_milestone_keywords(mid)` - Get keywords for milestone(s)
- `get_milestone_subjects(mid)` - Get subjects for milestone(s)
- `get_milestone_aspects(mid)` - Get aspects for milestone(s)
- `get_milestone_media(mid)` - Get media items for milestone(s)

These functions accept single or multiple milestone IDs and return
joined data frames.

### Print functions

Functions for formatted display of database entries:

- `print_milestone(mid, result = c("text", "html", "md"))` - Print
  complete milestone information
  - Includes authors, description, keywords, subjects, aspects,
    references
  - Multiple output formats: text, HTML, or markdown
  - Optional `include` parameter to select which sections to display
- `print_reference(rid, result = c("text", "html", "md", "bibtex"))` -
  Print formatted references
  - Standard citation formats plus BibTeX output
  - Accepts single or multiple reference IDs
- `print_author(aid, result = c("text", "html", "md"))` - Print author
  information
  - Includes birth/death dates and locations
  - Multiple output formats

### Search functions

Functions for searching and filtering milestones:

- `search_milestones(pattern, fields, output, ignore.case, ...)` -
  Full-text search across milestone fields
  - Regular expression support for flexible pattern matching
  - Search in description, tag, note, location, and other fields
  - Three output formats: “mid” (IDs), “print” (formatted), “data” (data
    frame)
- `search_keywords(pattern, ignore.case, output, ...)` - Search by
  milestone keywords
  - Find milestones tagged with specific keywords
  - Same output options as search_milestones()
- `search_authors(pattern, name_fields, ignore.case, output, ...)` -
  Search by author name
  - Find milestones associated with specific authors
  - Search across given names, last names, or both

## Example

``` r

library(milestoneR)

# Get all milestones
ms <- milestone()
cat("Total milestones:", nrow(ms), "\n")
#> Total milestones: 296

# Look at Halley's 1701 contour map milestone
halley <- ms |>
  subset(date_from_numeric == 1701)
cat("\nMilestone:", halley$tag, "\n")
#> 
#> Milestone: 1st contour map?
cat("Date:", halley$date_from, "\n")
#> Date: 1701

# Get related information using helper functions
authors <- get_milestone_authors(halley$mid)
cat("\nAuthor:", authors$givennames, authors$lname, "\n")
#> 
#> Author: Edmond Halley

keywords <- get_milestone_keywords(halley$mid)
cat("Keywords:", paste(keywords$keyword, collapse = ", "), "\n")
#> Keywords: contour map, isogonic

# Print the complete milestone in text format
cat("\n--- Complete Milestone (text format) ---\n")
#> 
#> --- Complete Milestone (text format) ---
print_milestone(halley$mid)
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
```

### Working with references

``` r

# Get references for a milestone
refs <- get_milestone_references(53)
cat("References for milestone 53:\n")
#> References for milestone 53:
refs |>
  subset(select = c(rid, bibtexkey, author, year)) |>
  print()
#>   rid    bibtexkey         author year
#> 1 290  Halley:1701 Halley, Edmund 1701
#> 2 458 Thrower:1981           <NA> 1981

# Print formatted reference
cat("\nFormatted reference (text):\n")
#> 
#> Formatted reference (text):
print_reference(refs$rid[1])
#> Halley, Edmund. (1701). "The Description and Uses of a New, and Correct Sea-Chart of the Whole World, Shewing Variations of the Compass". London: Author

# Print as BibTeX
cat("\nAs BibTeX:\n")
#> 
#> As BibTeX:
print_reference(refs$rid[1], bibtex = TRUE)
#> @article{Halley:1701,
#>   author = {Halley, Edmund},
#>   title = {The Description and Uses of a New, and Correct Sea-Chart of the Whole World, Shewing Variations of the Compass},
#>   year = {1701},
#>   publisher = {Author},
#>   address = {London}
#> }
```

### Searching milestones

The package provides flexible search functions for finding milestones by
text, keywords, or authors. The search term can be a regular expression
(via [`grepl()`](https://rdrr.io/r/base/grep.html)).

``` r

# Full-text search for "statistical" in descriptions, tags, and notes
stat_ids <- search_milestones("statistical")
cat("Found", length(stat_ids), "milestones mentioning 'statistical'\n")
#> Found 50 milestones mentioning 'statistical'
cat("First 5:", paste(head(stat_ids, 5), collapse = ", "), "\n")
#> First 5: 36, 38, 55, 76, 99

# Use regex to find "chart" OR "graph"
chart_ids <- search_milestones("chart|graph", fields = c("description", "tag"))
cat("\nFound", length(chart_ids), "milestones with 'chart' or 'graph'\n")
#> 
#> Found 132 milestones with 'chart' or 'graph'

# Search by keyword
contour_ids <- search_keywords("contour")
cat("\nMilestones tagged with 'contour':", paste(contour_ids, collapse = ", "), "\n")
#> 
#> Milestones tagged with 'contour': 65, 117, 145, 83, 53

# Search by author name
playfair_ids <- search_authors("Playfair")
cat("\nWilliam Playfair's milestones:", paste(playfair_ids, collapse = ", "), "\n")
#> 
#> William Playfair's milestones: 80, 89

# Get formatted output for one result
cat("\nFormatted milestone:\n")
#> 
#> Formatted milestone:
search_milestones("Florence Nightingale", fields = "description", output = "print")
#> [1829] Polar-area charts
#> Authors: André Michel Guerry
#> 
#> Polar-area charts (predating those by Florence Nightingale [1857]), showing frequency of events for cyclic phenomena
#> 
#> Location: France
#> Keywords: chart!polar, coxcomb
#> Subjects: Physical
#> Aspects: Statistics & Graphics
#> 
#> Media:
#>   - [image] Guerry's polar diagrams
#>   - [image] Guerry barcharts and polar diagrams
#> 
#> Note: The plate shows six polar diagrams for daily phenomena: direction of the wind in 8 sectors, births and deaths by hour of the day.
#> 
#> References:
#>   - Balbi, Adriano & Guerry, André-Michel. (1829). "Tableau des Variations météorologique comparées aux phénomènes physiologiques, d'aprés les observations faites à l'Obervatoire royal, et les recherches statistique les plus récentes". _Annales d'Hygiène Publique et de Médecine Légale_. 1. pp. 228-
```

### Filtering by date

``` r

# Find milestones from a specific time period
ms_1800s <- ms |>
  subset(date_from_numeric >= 1800 & date_from_numeric < 1900)
cat("Number of milestones from 1800-1899:", nrow(ms_1800s), "\n")
#> Number of milestones from 1800-1899: 97
cat("First few:\n")
#> First few:
ms_1800s |>
  subset(select = c(mid, date_from, tag)) |>
  head(3) |>
  print()
#> # A tibble: 3 × 3
#>     mid date_from tag                        
#>   <dbl> <chr>     <chr>                      
#> 1    87 1800      Coordinate paper           
#> 2    88 1800      Automatic time-series graph
#> 3    89 1801      Pie chart
```

## Vignettes

- [Getting Started with
  milestoneR](https://friendly.github.io/milestoneR/articles/getting-started.html):
  accessing, searching and printing milestones.
- [Visualizing
  Milestones](https://friendly.github.io/milestoneR/articles/visualizing-milestones.html):
  the history of data visualization as data, reproducing the density
  plots of Friendly (2005) and showing milestones by subject and aspect
  over time.
- [How To: Find Historical Graphs for Your
  Writing](https://friendly.github.io/milestoneR/articles/finding-graphs.html):
  a guide for writers and scholars to finding milestones, images and
  references.
- [Visualizing History: Details
  Matter](https://friendly.github.io/milestoneR/articles/details-matter.html)
  (on the website only; a draft): how the details of a plot (dots or
  densities, bandwidth, scaling, epochs) change what it says, and plots
  of the authors of the milestones with
  [`plot_author()`](https://friendly.github.io/milestoneR/reference/plot_author.md).
- [Themes in the History of Data
  Visualization](https://friendly.github.io/milestoneR/articles/themes.html)
  (on the website only): a classification of the milestones by theme,
  and how the themes changed over time, using mosaic displays,
  correspondence analysis and loglinear models.
- [Exploring
  Interactivity](https://friendly.github.io/milestoneR/articles/exploring-interactivity.html)
  (on the website only): a first look at an interactive plot of the
  milestones, made with `ggiraph`.

## See also

- The [original Milestones
  website](http://euclid.psych.yorku.ca/SCS/Gallery/milestone/). It
  started out as a LaTeX document. A collection of Perl scripts was used
  to fashion it into a set of HTML pages.

- PDF version: [Milestones in the History of Thematic Cartography,
  Statistical Graphics, and Data
  Visualization](http://euclid.psych.yorku.ca/SCS/Gallery/milestone/milestone.pdf)

- A [visual overview of
  milestones](http://euclid.psych.yorku.ca/SCS/Gallery/milestone/Visualization_Milestones.pdf)
  designed by Mario Kanno

## References

Friendly, M. & Denis, D. J. (2001). Milestones in the History of
Thematic Cartography, Statistical Graphics, and Data Visualization.
<https://www.datavis.ca/milestones/>

Friendly, M. (1994). Mosaic Displays for Multi-way Contingency Tables.
*Journal of the American Statistical Association*, 89, 190–200.
[doi:10.1080/01621459.1994.10476460](https://doi.org/10.1080/01621459.1994.10476460).
[PDF](https://friendly.github.io/papers/jasa94-mosaics.pdf)

Friendly, M. (2002). A Brief History of the Mosaic Display. *Journal of
Computational and Graphical Statistics*, 11(1), 89–107.
[doi:10.1198/106186002317375631](https://doi.org/10.1198/106186002317375631).
[PDF](https://friendly.github.io/papers/moshist.pdf)

Friendly, M. (2005). Milestones in the History of Data Visualization: A
Case Study in Statistical Historiography. In C. Weihs & W. Gaul (Eds.),
*Classification: The Ubiquitous Challenge* (pp. 34–52). Springer.
[doi:10.1007/3-540-28084-7_4](https://doi.org/10.1007/3-540-28084-7_4).
[PDF](https://friendly.github.io/papers/gfkl.pdf)

Friendly, M. (2008a). A Brief History of Data Visualization. In C. Chen,
W. Härdle, & A. Unwin (Eds.), *Handbook of Data Visualization*
(pp. 15–56). Springer-Verlag.
[doi:10.1007/978-3-540-33037-0_2](https://doi.org/10.1007/978-3-540-33037-0_2).
[PDF](https://friendly.github.io/papers/hbook.pdf)

Friendly, M. (2008b). The Golden Age of Statistical Graphics.
*Statistical Science*, 23(4), 502–535.
[doi:10.1214/08-STS268](https://doi.org/10.1214/08-STS268).
[PDF](https://friendly.github.io/papers/golden-STS268.pdf)

Friendly, M., Sigal, M. & Harnanansingh, D. (2015). The Milestones
Project: A Database for the History of Data Visualization. In C.
Kostelnick & M. Kimball (Eds.), *Visible Numbers: Essays on the History
of Statistical Graphics*, Chapter 10. London, UK: Ashgate Press.
[PDF](https://friendly.github.io/papers/MilestonesProject.pdf)

Friendly, M. (2017). Visions of the Past, Present and Future of Data
Visualization: Graphical Successes from the Golden Age. Talk, Rostock
Retreat, June 2017.
[Slides](https://friendly.github.io/papers/Rostock-2x2.pdf)

Friendly, M. (2019). Mining Gems from the History of Data Visualization.
In S. Rendgen (Ed.), *The History of Information Graphics*
(pp. 225–248). Taschen.

Friendly, M. & Wainer, H. (2021). *A History of Data Visualization and
Graphic Communication*. Cambridge, MA: Harvard University Press.
[doi:10.4159/9780674259034](https://doi.org/10.4159/9780674259034)

More papers and talks on the history of data visualization are listed at
<https://friendly.github.io/papers/>.
