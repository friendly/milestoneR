# Print reference entries in various formats

Format and print reference entries from the milestones database as text,
HTML, or BibTeX.

## Usage

``` r
print_reference(
  ref,
  result = c("text", "html", "md", "markdown", "bibtex"),
  bibtex = FALSE
)
```

## Arguments

- ref:

  A data frame from the
  [`reference()`](https://friendly.github.io/milestoneR/reference/reference.md)
  table (one or more rows), or a numeric vector of reference IDs (rid)
  to look up

- result:

  Output format: "text" for plain text citation (default), "html" for
  HTML formatted citation, "md" or "markdown" for markdown format, or
  "bibtex" for BibTeX entry

- bibtex:

  Logical; if TRUE, output as BibTeX entry (overrides `result`). Default
  is FALSE.

## Value

A character vector with the formatted references (invisibly). The
formatted references are also printed to the console.

## Details

The function formats references according to the reference type
(article, book, incollection, inproceedings). When `bibtex = TRUE`, it
generates a proper BibTeX entry using the `bibtexkey` field.

If multiple references are provided (either as multiple rows or multiple
IDs), each reference is printed on a separate line with a blank line
between them.

## Examples

``` r
# Get references and print the first one
refs <- reference()
print_reference(refs[1, ])
#> LLull, Ramon. (1274-1283). "Artifitium Electionis Personarum". [Biblioteca Apostolica Vaticana, Cod. Vat. lat. 9332, f. 11r-12v] 

# Print multiple references
print_reference(refs[1:3, ])
#> LLull, Ramon. (1274-1283). "Artifitium Electionis Personarum". [Biblioteca Apostolica Vaticana, Cod. Vat. lat. 9332, f. 11r-12v] 
#> 
#> Oresme, Nicole. (1482). "Tractatus De Latitudinibus Formarum". Padova. [Loc{BL: IA 3Q024}] 
#> 
#> da Vinci, Leonardo. (1500). _Notebooks_. Vol. M, Verso 40. Paris: Manuscripts of the Institute of France. [(c. 1500)] 

# Print as HTML
print_reference(refs[1, ], result = "html")
#> <strong>LLull, Ramon</strong>. (1274-1283). "Artifitium Electionis Personarum". [Biblioteca Apostolica Vaticana, Cod. Vat. lat. 9332, f. 11r-12v] 

# Print as markdown
print_reference(refs[1, ], result = "md")
#> **LLull, Ramon**. (1274-1283). "Artifitium Electionis Personarum". [Biblioteca Apostolica Vaticana, Cod. Vat. lat. 9332, f. 11r-12v] 

# Print as BibTeX
print_reference(refs[1, ], bibtex = TRUE)
#> @article{Llull:1280,
#>   author = {LLull, Ramon},
#>   title = {Artifitium Electionis Personarum},
#>   year = {1274-1283},
#>   note = {Biblioteca Apostolica Vaticana, Cod. Vat. lat. 9332, f. 11r-12v}
#> } 

# Look up by reference ID
print_reference(261)
#> LLull, Ramon. (1274-1283). "Artifitium Electionis Personarum". [Biblioteca Apostolica Vaticana, Cod. Vat. lat. 9332, f. 11r-12v] 

# Look up multiple IDs
print_reference(c(261, 262, 263))
#> LLull, Ramon. (1274-1283). "Artifitium Electionis Personarum". [Biblioteca Apostolica Vaticana, Cod. Vat. lat. 9332, f. 11r-12v] 
#> 
#> Oresme, Nicole. (1482). "Tractatus De Latitudinibus Formarum". Padova. [Loc{BL: IA 3Q024}] 
#> 
#> da Vinci, Leonardo. (1500). _Notebooks_. Vol. M, Verso 40. Paris: Manuscripts of the Institute of France. [(c. 1500)] 
```
