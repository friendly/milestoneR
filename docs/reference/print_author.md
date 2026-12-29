# Print author entries in various formats

Format and print author entries from the milestones database as text,
HTML, or markdown.

## Usage

``` r
print_author(aut, result = c("text", "html", "md", "markdown"))
```

## Arguments

- aut:

  A data frame from the
  [`authors()`](https://friendly.github.io/milestoneR/reference/authors.md)
  table (one or more rows), or a numeric vector of author IDs (aid) to
  look up

- result:

  Output format: "text" for plain text (default), "html" for HTML
  formatted output, or "md"/"markdown" for markdown format

## Value

A character vector with the formatted author entries (invisibly). The
formatted entries are also printed to the console.

## Details

The function formats author information including name, birth/death
places and dates, and notes. Missing values are handled gracefully.

If multiple authors are provided (either as multiple rows or multiple
IDs), each author is printed on a separate line with a blank line
between them.

## Examples

``` r
# Get authors and print the first one
aut <- authors()
print_author(aut[1, ])
#> Edwin A. Abbott; born: Marylebone, Middlesex, England (1838-12-20); died: London, England (1926-10-12) 

# Print multiple authors
print_author(aut[1:3, ])
#> Edwin A. Abbott; born: Marylebone, Middlesex, England (1838-12-20); died: London, England (1926-10-12) 
#> 
#> Gottfried Achenwall; born: Elbing, Germany (1719-10-20); died: Göttingen, Germany (1772-05-01) 
#> 
#> Howard H. Aiken; born: Hoboken, NJ, USA (1900-03-09); died: St Louis, MO, USA 

# Print as HTML
print_author(aut[1, ], result = "html")
#> <strong>Edwin A. Abbott</strong>; <strong>born</strong>: Marylebone, Middlesex, England (1838-12-20); <strong>died</strong>: London, England (1926-10-12) 

# Print as markdown
print_author(aut[1, ], result = "md")
#> **Edwin A. Abbott**; **born**: Marylebone, Middlesex, England (1838-12-20); **died**: London, England (1926-10-12) 

# Look up by author ID
print_author(2)
#> Edwin A. Abbott; born: Marylebone, Middlesex, England (1838-12-20); died: London, England (1926-10-12) 

# Look up multiple IDs
print_author(c(2, 3, 4))
#> Edwin A. Abbott; born: Marylebone, Middlesex, England (1838-12-20); died: London, England (1926-10-12) 
#> 
#> Gottfried Achenwall; born: Elbing, Germany (1719-10-20); died: Göttingen, Germany (1772-05-01) 
#> 
#> Howard H. Aiken; born: Hoboken, NJ, USA (1900-03-09); died: St Louis, MO, USA 
```
