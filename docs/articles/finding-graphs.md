# How To: Find Historical Graphs for Your Writing

This guide is for writers, students and scholars who are writing about
the history of graphs, maps and data visualization, and want to find out
about a particular graph, person, kind of chart or period: who did it
first, when and where, what it looked like, and what to read or cite
about it.

The Milestones Project website, <https://www.datavis.ca/milestones/>,
was designed for this. It had a search box (a full-text index of all
milestones, sorted by relevance or by date) and a Google search of the
site. Since the server was restored in November 2026 the website has not
been working, but all of its content is in this package. This guide
shows how to answer the same kinds of questions in R. It assumes only a
little R; you can copy the code and change the search terms.

``` r
library(milestoneR)
```

## The three search functions

| Function                                                                                      | Searches                                                                                 | Example                        |
|-----------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------|--------------------------------|
| [`search_milestones()`](https://friendly.github.io/milestoneR/reference/search_milestones.md) | the text of the milestones: by default the `description`, `tag` (short title) and `note` | `search_milestones("contour")` |
| [`search_keywords()`](https://friendly.github.io/milestoneR/reference/search_keywords.md)     | the keywords attached to each milestone                                                  | `search_keywords("pie chart")` |
| [`search_authors()`](https://friendly.github.io/milestoneR/reference/search_authors.md)       | the names of the people (or organizations) credited                                      | `search_authors("Playfair")`   |

Each returns the ids (`mid`) of the milestones it finds. Add
`output = "print"` to see them in full, or `output = "data"` to get a
data frame. The search term is a *regular expression*, so
`"chart|graph"` means “chart” or “graph”; case is ignored.

[`print_milestone()`](https://friendly.github.io/milestoneR/reference/print_milestone.md)
shows milestones in full, as plain text (the default), Markdown
(`result = "md"`) or HTML (`result = "html"`).

## Recipes

### Who did what? Searching by person

Suppose you are writing about Florence Nightingale.

``` r
fn <- search_authors("Nightingale")
fn
#> [1] 129
print_milestone(fn)
#> [1857] Coxcombs
#> Authors: Florence Nightingale
#> 
#> Polar area charts, known as "coxcombs'' (used in a campaign to improve sanitary conditions of army)
#> 
#> Location: England, UK
#> Keywords: chart!polar, coordinates!polar, coxcomb
#> Subjects: Human
#> Aspects: Statistics & Graphics
#> 
#> Media:
#>   - [image] re-creation of a coxcomb
#>   - [image] Nightingale coxcomb
#>   - [image] Nightingale portrait
#>   - [link] JSE article: A Dialogue with Florence Nightingale
#>   - [link] Florence Nightingale's Statistical Diagrams
#>   - [link] Florence Nightingale by I. Bernard Cohen
#>   - [image] Coxcomb of Cholera deaths by William Farr
#>   - [image] Coxcomb of London Plague by William Farr
#>   - [link] Graphs by Andre-Michel Guerry in 1829
#>   - [image] William Farr portrait
#> 
#> Note: Florence Nightingale is often credited with the invention of this form of a polar area chart,
#> however it is likely that she got the idea from William Farr.  The earliest known use of this
#> graphic form is by Andre-Michel Guerry in 1829.
#> See the link above.
#> 
#> References:
#>   - Nightingale, Florence. (1857). "Mortality of the British Army". London: Harrison and Sons
#>   - Farr, William. (1852). "Report on the Mortality from Cholera in England, 1848-1849". London: HMSO
```

[`print_author()`](https://friendly.github.io/milestoneR/reference/print_author.md)
gives the dates and places of birth and death, useful for a first
mention or a caption:

``` r
aut <- authors()
print_author(subset(aut, lname == "Nightingale"))
#> Florence Nightingale; born: Florence, Italy (1820-05-12); died: East Wellow, England
```

### Where did a kind of graph come from?

For a *kind* of graph, search the keywords as well as the text, since a
milestone may be tagged “pie chart” without using those words in its
description.

``` r
search_keywords("pie chart")
#> [1] 200  89
search_milestones("pie", fields = "tag")
#> [1] 89
```

The keyword search finds two milestones, the text search only one.
Combine them with [`union()`](https://rdrr.io/r/base/sets.html), and
look at the results in date order:

``` r
pie <- union(search_keywords("pie chart"), search_milestones("pie", fields = "tag"))
ms <- milestone()
pie_ms <- ms[ms$mid %in% pie, ]
pie_ms[order(pie_ms$date_from_numeric), c("mid", "date_from", "tag")]
#>     mid date_from              tag
#> 89   89      1801        Pie chart
#> 200 200      1926 Test of graphics
```

To see which keywords exist, look at the
[`keyword()`](https://friendly.github.io/milestoneR/reference/keyword.md)
table, e.g. `grep("map", keyword()$name, value = TRUE)`.

Many tags mark a “first”, written as “1st”. To list them all:

``` r
firsts <- search_milestones("^1st", fields = "tag", output = "data")
head(firsts[order(firsts$date_from_numeric), c("date_from", "tag")], 10)
#>    date_from                        tag
#> 2     550 BC             1st world map?
#> 3     366 BC              1st route map
#> 24      1570           1st modern atlas
#> 28      1603 1st world map with isogons
#> 34      1623         1st adding machine
#> 38      1644             1st data graph
#> 41      1654     1st econometric survey
#> 42      1657    1st text on probability
#> 45      1666        1st complete census
#> 49      1686            1st weather map
```

(Claims of a “first” are the best available evidence, not certainties;
many are marked with a “?”.)

### Searching for a topic

For a topic, such as graphs of disease, list several words that might be
used, separated by `|`. Use `\\b` to match the start of a word, so that,
e.g., `"\\bplague"` does not match other words that contain it.

``` r
dis <- search_milestones("cholera|disease|epidemic|\\bplague|mortality",
                         output = "data")
dis[order(dis$date_from_numeric), c("mid", "date_from", "tag")]
#>     mid date_from                   tag
#> 47   47      1671       Mortality table
#> 51   51      1693  1st mortality tables
#> 86   86      1798      1st disease maps
#> 98   98      1825        Gompertz curve
#> 101 101      1828      Mortality curves
#> 126 126      1855    Dot map of disease
#> 165 165      1884    Alignment diagrams
#> 205 205      1929 Electroencephalograph
```

Check the results, in both directions:

- Some matches are only in passing. The electroencephalograph (1929) and
  the alignment diagrams (1884) are found because their `note` mentions
  disease or mortality. To search only the main text, use
  `fields = c("tag", "description")`.
- A word search also misses items that use other words. Nightingale’s
  coxcombs (1857) are about the deaths of soldiers from disease, but the
  description speaks of “sanitary conditions”. Searching by person, or
  by keyword, finds such items, and the references and links of the
  items you find will lead to others.

### What was happening in a period, or a place?

Filter the
[`milestone()`](https://friendly.github.io/milestoneR/reference/milestone.md)
table by date (`date_from_numeric`) or by `location`. For example,
milestones in France from 1820 to 1870:

``` r
fr <- subset(ms, date_from_numeric >= 1820 & date_from_numeric < 1870 &
                 grepl("France", location))
fr[order(fr$date_from_numeric), c("mid", "date_from", "tag")]
#>     mid date_from                          tag
#> 96   96      1821                  Ogive curve
#> 99   99      1826               Choropleth map
#> 100 100      1827               1st photograph
#> 102 102      1829            Polar-area charts
#> 103 103      1829   Comparative choropleth map
#> 105 105      1830    1st dot map of population
#> 107 107      1833             Moral statistics
#> 108 108      1833         Graphical rank lists
#> 111 111      1836      Industry and population
#> 112 112      1836 Mapping prostitutes in Paris
#> 116 116      1839         Photographic process
#> 117 117      1843      Contour map of 3D table
#> 118 118      1843            Polar coordinates
#> 120 120      1844            Tableau-graphique
#> 121 121      1846             Logarithmic grid
#> 123 123      1851            Map with diagrams
#> 287 290      1854      Ordonnateur Statistique
#> 133 133      1868         Diagrams in textbook
#> 135 135      1869                     Flow map
```

The periods used in the history of data visualization (the “Golden Age”,
and so on) are given by
[`define_epochs()`](https://friendly.github.io/milestoneR/reference/epochs.md);
see
[`vignette("visualizing-milestones")`](https://friendly.github.io/milestoneR/articles/visualizing-milestones.md).

## Images and links

Most milestones have images, and links to further information, in the
`mediaitem` table.
[`get_milestone_media()`](https://friendly.github.io/milestoneR/reference/get_milestone_media.md)
gets them for one or more milestones:

``` r
med <- get_milestone_media(fn)
med[, c("type", "title")]
#>      type                                             title
#> 634 image                          re-creation of a coxcomb
#> 635 image                               Nightingale coxcomb
#> 636 image                              Nightingale portrait
#> 637  link JSE article: A Dialogue with Florence Nightingale
#> 638  link       Florence Nightingale's Statistical Diagrams
#> 639  link          Florence Nightingale by I. Bernard Cohen
#> 640 image         Coxcomb of Cholera deaths by William Farr
#> 641 image          Coxcomb of London Plague by William Farr
#> 642  link             Graphs by Andre-Michel Guerry in 1829
#> 643 image                             William Farr portrait
```

The `url` field gives the address of each image or link. The images are
on the datavis.ca server; the addresses are stored as
`http://datavis.ca/...`, and it is best to use the secure form,
`https://www.datavis.ca/...`:

``` r
img <- subset(med, type == "image")
img$url <- sub("^http://datavis.ca/", "https://www.datavis.ca/", img$url)
img[, c("title", "url")]
#>                                         title
#> 634                  re-creation of a coxcomb
#> 635                       Nightingale coxcomb
#> 636                      Nightingale portrait
#> 640 Coxcomb of Cholera deaths by William Farr
#> 641  Coxcomb of London Plague by William Farr
#> 643                     William Farr portrait
#>                                                                                            url
#> 634                         https://www.datavis.ca/milestones/uploads/images/icons/coxcomb.gif
#> 635                              https://www.datavis.ca/milestones/uploads/images/coxcomb3.jpg
#> 636                 https://www.datavis.ca/milestones/uploads/images/portraits/nightingale.jpg
#> 640 https://www.datavis.ca/milestones/uploads/images/nightingale/coxcomb_cholera-mortality.jpg
#> 641    https://www.datavis.ca/milestones/uploads/images/nightingale/coxcomb-plagues-london.jpg
#> 643                 https://www.datavis.ca/milestones/uploads/images/portraits/WilliamFarr.jpg
```

For example, here is the image titled “Nightingale coxcomb”:

![Nightingale
coxcomb](https://www.datavis.ca/milestones/uploads/images/coxcomb3.jpg)

Nightingale coxcomb

Before reproducing an image in print, check its source and rights: many
are from library and museum collections. The `source` and `caption`
fields of `mediaitem` say where some of them came from.

## References and citations

Each milestone is linked to references for it.
[`get_milestone_references()`](https://friendly.github.io/milestoneR/reference/get_milestone_references.md)
finds them, and
[`print_reference()`](https://friendly.github.io/milestoneR/reference/print_reference.md)
formats them, as text or as BibTeX for a reference manager or LaTeX:

``` r
refs <- get_milestone_references(fn)
print_reference(refs)
#> Nightingale, Florence. (1857). "Mortality of the British Army". London: Harrison and Sons 
#> 
#> Farr, William. (1852). "Report on the Mortality from Cholera in England, 1848-1849". London: HMSO
print_reference(refs[1, ], bibtex = TRUE)
#> @book{Nightingale:1857,
#>   author = {Nightingale, Florence},
#>   title = {Mortality of the British Army},
#>   booktitle = {Mortality of the British Army},
#>   year = {1857},
#>   publisher = {Harrison and Sons},
#>   address = {London}
#> }
```

To cite the Milestones Project itself, cite Friendly et al. (2015) or
Friendly (2005) (see the README), or this package:

``` r
citation("milestoneR")
```

## Taking notes

`print_milestone(result = "md")` gives Markdown, which can be pasted
into a document, or written to a file of notes for a set of milestones:

``` r
notes <- capture.output(print_milestone(dis$mid[1:2], result = "md"))
cat(head(notes, 12), sep = "\n")
#> ## [1671] Mortality table
#> **Authors:** Jan de Witt
#> 
#> First attempt to determine scientifically what should be the purchase price of annuities, using mortality tables
#> 
#> **Location:** Netherlands
#> **Keywords:** annuity
#> **Subjects:** Physical
#> **Aspects:** Statistics & Graphics
#> 
#> ### Media
#> - **de Witt portrait**
```

``` r
writeLines(capture.output(print_milestone(dis$mid, result = "md")), "disease-graphs.md")
```

To keep the results as a table, e.g. for a spreadsheet:

``` r
write.csv(dis[, c("mid", "date_from", "tag", "location", "description")],
          "disease-graphs.csv", row.names = FALSE)
```

## From the website’s search to R

The website’s search box had a query language. Here is how to do the
same things in R.

| On the website          | In R                                                                        |
|-------------------------|-----------------------------------------------------------------------------|
| `Minard`                | `search_milestones("Minard")` (text) or `search_authors("Minard")` (people) |
| `map AND contour`       | `intersect(search_milestones("map"), search_milestones("contour"))`         |
| `map OR chart`          | `search_milestones("map|chart")`                                            |
| `map NOT weather`       | `setdiff(search_milestones("map"), search_milestones("weather"))`           |
| `"flow map"` (a phrase) | `search_milestones("flow map")`                                             |
| `statist*` (wildcard)   | `search_milestones("\\bstatist")` (any word starting with “statist”)        |
| Sort by date            | `output = "data"`, then `res[order(res$date_from_numeric), ]`               |

Fuzzy matching (e.g. allowing for misspellings) is not available, but
[`agrep()`](https://rdrr.io/r/base/agrep.html) in base R can do
something similar.

## Found an error, or something missing?

The Milestones Project is a work in progress. If you find an error, or
know of a milestone, image or reference that should be included, please
open an issue at <https://github.com/friendly/milestoneR/issues>.
