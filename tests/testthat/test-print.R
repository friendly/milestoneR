# print_milestone(), print_milestone_cli(), print_author(), print_reference(), and the
# print method for epochs. Fixture: Halley's 1701 contour map (mid 53), its author and its
# first reference (rid 290).
#
# The expect_match() tests check that each format contains the key text. The snapshot tests
# (tests/testthat/_snaps/print.md) record the whole output, so that any change in layout
# shows up; after a deliberate change, accept the new output with
# testthat::snapshot_accept("print"). Snapshot tests are skipped on CRAN.

halley_aid <- function() {
  a <- authors()
  a$aid[a$lname %in% "Halley"]
}

test_that("print_milestone(): each format has the key text", {
  out <- list()
  for (fmt in c("text", "md", "html")) {
    expect_output(out[[fmt]] <- print_milestone(53, result = fmt), "contour map")
  }
  for (fmt in names(out)) {
    expect_type(out[[fmt]], "character")
    expect_length(out[[fmt]], 1)
    aspect <- if (fmt == "html") "Statistics &amp; Graphics" else "Statistics & Graphics"
    for (s in c("1701", "Halley", "contour map", "isogonic", "Physical", aspect,
                "Sea-Chart")) {
      expect_match(out[[fmt]], s, fixed = TRUE, info = paste(fmt, s))
    }
  }
  expect_match(out$text, "^\\[1701\\] 1st contour map\\?")
  expect_match(out$md, "^## \\[1701\\] 1st contour map\\?")
  expect_match(out$md, "### References", fixed = TRUE)
  expect_match(out$html, '^<div id="milestone-53">')
  expect_match(out$html, "halley-map.jpg", fixed = TRUE)
})

test_that("print_milestone(result = 'md'): field lines are separate paragraphs", {
  # Single newlines would run them together when rendered
  capture.output(out <- print_milestone(53, result = "md"))
  expect_match(out, "**Keywords:** contour map, isogonic\n\n**Subjects:** Physical\n\n**Aspects:**",
               fixed = TRUE)
  # with only one of them, no stray blank lines
  capture.output(out <- print_milestone(53, result = "md", include = "subjects"))
  expect_true(endsWith(out, "\n\n**Subjects:** Physical"))
})

test_that("HTML output escapes text, but keeps the entities still in the data", {
  capture.output(out <- print_milestone(53, result = "html"))
  expect_match(out, "Statistics &amp; Graphics", fixed = TRUE)
  expect_no_match(out, "Statistics & Graphics", fixed = TRUE)

  # Markup characters in a milestone's text
  m <- milestone()
  m <- m[m$mid == 53, ]
  m$tag <- "<b>Maps & charts</b>"
  m$description <- 'x < y, "quoted"'
  capture.output(out <- print_milestone(m, result = "html", include = character()))
  expect_match(out, "&lt;b&gt;Maps &amp; charts&lt;/b&gt;", fixed = TRUE)
  expect_match(out, '<p>x &lt; y, "quoted"</p>', fixed = TRUE)
  expect_no_match(out, "<b>", fixed = TRUE)

  # An accented name prints as it is; a bare & in a reference is escaped. (Entities in the
  # text are kept: see the .html_escape() tests below.)
  a <- authors()
  a <- a[a$lname %in% "Lumière", ][1, ]
  capture.output(out <- print_author(a, result = "html"))
  expect_match(out, "Lumière", fixed = TRUE)
  r <- reference()
  r <- r[grepl(" & ", r$author, fixed = TRUE), ][1, ]
  capture.output(out <- print_reference(r, result = "html"))
  expect_match(out, " &amp; ", fixed = TRUE)
})

test_that(".html_escape()", {
  expect_equal(.html_escape("a < b > c & d"), "a &lt; b &gt; c &amp; d")
  expect_equal(.html_escape("&eacute; &#039; &#x27; &amp;"), "&eacute; &#039; &#x27; &amp;")
  expect_equal(.html_escape('say "hi"'), 'say "hi"')
  expect_equal(.html_escape('a?x=1&y="2"', attr = TRUE), "a?x=1&amp;y=&quot;2&quot;")
  expect_equal(.html_escape(c("&", NA)), c("&amp;", NA))
  expect_equal(.html_escape(1:2), 1:2)
})

test_that("print_milestone(): 'markdown' is the same as 'md'", {
  expect_identical(capture.output(print_milestone(53, result = "markdown")),
                   capture.output(print_milestone(53, result = "md")))
})

test_that("print_milestone(): a data frame row is the same as its mid", {
  m <- milestone()
  expect_identical(capture.output(print_milestone(m[m$mid == 53, ])),
                   capture.output(print_milestone(53)))
})

test_that("print_milestone(): include selects the sections", {
  capture.output(out <- print_milestone(53, include = "authors"))
  expect_match(out, "Authors: Edmond Halley", fixed = TRUE)
  for (s in c("Keywords:", "Subjects:", "Aspects:", "Media:", "References:")) {
    expect_no_match(out, s, fixed = TRUE)
  }
  capture.output(out <- print_milestone(53, include = "references"))
  expect_match(out, "References:", fixed = TRUE)
  expect_no_match(out, "Keywords:", fixed = TRUE)
})

test_that("print_milestone(): several milestones, one string each", {
  capture.output(out <- print_milestone(c(53, 54, 55)))
  expect_length(out, 3)
  expect_match(out[1], "Halley")
})

test_that("print_milestone(): ids that don't exist", {
  expect_error(print_milestone(9999), "not found: 9999")
  expect_warning(capture.output(out <- print_milestone(c(53, 9999))), "not found: 9999")
  expect_length(out, 1)
  expect_error(print_milestone(milestone()[0, ]), "at least one row")
  expect_error(print_milestone(53, result = "pdf"))
})

test_that("print_milestone(result = 'cli') and print_milestone_cli()", {
  expect_message(out <- print_milestone(53, result = "cli"), "contour map")
  expect_null(out)
  cli_out <- cli::cli_fmt(print_milestone(53, result = "cli"))
  expect_true(any(grepl("Halley", cli_out)))
  expect_true(any(grepl("References", cli_out)))
  expect_identical(cli::cli_fmt(print_milestone_cli(53)), cli_out)
})

test_that("print_author(): formats, and lookup by aid", {
  aid <- halley_aid()
  expect_length(aid, 1)
  for (fmt in c("text", "md", "html")) {
    capture.output(out <- print_author(aid, result = fmt))
    expect_match(out, "Edmond", info = fmt)
    expect_match(out, "Halley", info = fmt)
    expect_match(out, "1656", info = fmt)
  }
  a <- authors()
  expect_identical(capture.output(print_author(a[a$aid == aid, ])),
                   capture.output(print_author(aid)))
  expect_error(print_author(99999), "not found")
})

test_that("print_reference(): formats, BibTeX, and lookup by rid", {
  for (fmt in c("text", "md", "html")) {
    capture.output(out <- print_reference(290, result = fmt))
    expect_match(out, "Halley", info = fmt)
    expect_match(out, "Sea-Chart", info = fmt)
    expect_match(out, "1701", info = fmt)
  }
  capture.output(bib <- print_reference(290, bibtex = TRUE))
  expect_match(bib, "^@article\\{Halley:1701,")
  expect_match(bib, "year = {1701}", fixed = TRUE)
  capture.output(bib2 <- print_reference(290, result = "bibtex"))
  expect_identical(bib2, bib)
  expect_error(print_reference(99999), "not found")
})

test_that("references show the same fields in every format, including cli", {
  r <- reference()
  fmt <- function(rid) {
    x <- r[r$rid == rid, ]
    list(text = .format_text_reference(x), md = .format_markdown_reference(x),
         html = .format_html_reference(x), cli = .format_cli_reference(x))
  }

  # Halley 1701 (rid 290): an article with a publisher and address, but no journal
  for (o in fmt(290)) expect_match(o, "London: Author", fixed = TRUE)

  # A book title is in italics, not in quotes (Flatland, rid 365)
  out <- fmt(365)
  expect_match(out$text, "_Flatland: A Romance of Many Dimensions_", fixed = TRUE)
  expect_match(out$md, "*Flatland: A Romance of Many Dimensions*", fixed = TRUE)
  expect_match(out$html, "<em>Flatland: A Romance of Many Dimensions</em>", fixed = TRUE)
  expect_match(out$cli, "{.emph Flatland: A Romance of Many Dimensions}", fixed = TRUE)
  for (o in out) expect_no_match(o, '"Flatland', fixed = TRUE)

  # An article: title in quotes, journal in italics, volume(number); an author ending in
  # a period doesn't get a second one (rid 364, "John, V.")
  for (o in fmt(364)) {
    expect_match(o, '"Statistik - Eine Etymologisch Skizze"', fixed = TRUE)
    expect_match(o, "46(4). pp. 656-679", fixed = TRUE)
    expect_no_match(o, "..", fixed = TRUE)
  }

  # A chapter: "In:" before the book title (rid 279)
  for (o in fmt(279)) expect_match(o, "In: ", fixed = TRUE)

  # An edited volume with no author leads with its editor(s) (rid 458; rid 478, two)
  out <- fmt(458)
  expect_match(out$text, "^Thrower, N. J. W. \\(Ed\\.\\)\\. \\(1981\\)")
  expect_match(out$html, "^<strong>Thrower, N. J. W. \\(Ed\\.\\)</strong>")
  for (o in out) expect_no_match(o, "(Ed. Thrower", fixed = TRUE)
  expect_match(fmt(478)$text, "^R. Tomlinson & B. Petchenik \\(Eds\\.\\)")
})

test_that("md and html references agree for every reference, apart from markup", {
  r <- reference()
  strip_md <- function(x) gsub("*", "", x, fixed = TRUE)
  strip_html <- function(x) {
    x <- gsub("<[^>]+>", "", x)
    x <- gsub("&lt;", "<", x, fixed = TRUE)
    x <- gsub("&gt;", ">", x, fixed = TRUE)
    gsub("&amp;", "&", x, fixed = TRUE)
  }
  md <- vapply(seq_len(nrow(r)), function(i) .format_markdown_reference(r[i, ]), "")
  html <- vapply(seq_len(nrow(r)), function(i) .format_html_reference(r[i, ]), "")
  expect_equal(r$rid[strip_md(md) != strip_html(html)], numeric(0))
})

test_that("print method for epochs", {
  expect_output(print(define_epochs()), "Number of epochs: 8")
  expect_output(print(define_epochs()), "1850-1900: Golden Age", fixed = TRUE)
  e <- define_epochs()
  capture.output(v <- withVisible(print(e)))
  expect_false(v$visible)
  expect_identical(v$value, e)
})

# Snapshots ---------------------------------------------------------------------------

test_that("snapshot: print_milestone() in each format", {
  expect_snapshot(print_milestone(53))
  expect_snapshot(print_milestone(53, result = "md"))
  expect_snapshot(print_milestone(53, result = "html"))
  expect_snapshot(print_milestone(53, result = "cli"))
})

test_that("snapshot: print_author(), print_reference(), epochs", {
  expect_snapshot(print_author(halley_aid()))
  expect_snapshot(print_reference(290, bibtex = TRUE))
  expect_snapshot(print(define_epochs()))  # not extend = TRUE: it ends at the current year
})
