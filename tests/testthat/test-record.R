# milestone_record(): the editor's view of one milestone, from the package data or from a
# folder of YAML files, with flags for problems. Fixtures: Playfair's 1786 bar chart (mid
# 80, no location, LaTeX in its reference's note), his 1801 pie chart (no flags), Miletus
# (a BC date with a label) and Ptolemy (a date range).
#
# The snapshot (tests/testthat/_snaps/record.md) records the printed layout; after a
# deliberate change, accept it with testthat::snapshot_accept("record"). Snapshot tests are
# skipped on CRAN.

# A YAML folder exported from the package data, once for the whole file
rec_dir <- file.path(tempdir(), "test-record-yaml")
unlink(rec_dir, recursive = TRUE)
suppressMessages(export_milestones_yaml(rec_dir, quiet = TRUE))

# A folder holding the shared files and one milestone file, written from `lines`
one_file_dir <- function(lines, name = "1786Playfair.yaml") {
  d <- tempfile("record-")
  dir.create(file.path(d, "milestones"), recursive = TRUE)
  file.copy(file.path(rec_dir, c("authors.yaml", "references.yaml", "vocabulary.yaml")), d)
  writeLines(lines, file.path(d, "milestones", name), useBytes = TRUE)
  d
}
playfair_lines <- function() readLines(file.path(rec_dir, "milestones", "1786Playfair.yaml"),
                                       encoding = "UTF-8")

test_that("a record by id and by slug are the same, with every field", {
  r <- milestone_record(80)
  expect_s3_class(r, "milestone_record")
  expect_equal(milestone_record("1786Playfair"), r)
  expect_named(r, c("slug", "id", "date", "date_label", "tag", "description", "location",
                    "aspect", "subject", "status", "added", "modified", "note", "extra",
                    "authors", "keywords", "references", "media", "nomination",
                    "contributors", "flags", "source"))
  expect_equal(r$slug, "1786Playfair")
  expect_equal(r$date, 1786)
  expect_equal(r$authors, "Playfair, William")
  expect_equal(r$references$key, "Playfair:1786")
  expect_equal(r$added, "2008-07-17")
  expect_equal(r$aspect, "Statistics & Graphics")
  expect_equal(nrow(r$media), 4)
  expect_equal(r$media$file[2], "playfair-wheat1.gif")
  expect_true(is.na(r$media$file[1]))
  expect_match(r$media$url[1], "^http")
  expect_equal(r$source, "package data")
})

test_that("dates: a range, and a label when the number alone isn't how it is shown", {
  expect_equal(milestone_record("90Ptolemy")$date, c(90, 150))
  expect_true(is.na(milestone_record("90Ptolemy")$date_label))
  miletus <- milestone_record("550BCMiletus")
  expect_equal(miletus$date, -550)
  expect_equal(miletus$date_label, c("550 BC", "ca. 550 BC"))
})

test_that("flags: Playfair 1786 has no location, and LaTeX in its reference", {
  f <- milestone_record(80)$flags
  expect_length(f, 2)
  expect_equal(f[1], "no location")
  expect_match(f[2], "LaTeX markup in reference Playfair:1786 (note): \\emph{", fixed = TRUE)
  expect_length(milestone_record("1801Playfair")$flags, 0)
})

test_that("flags: Minard 1869 has an unmatched quote, and a link with a file path", {
  f <- milestone_record("1869Minard")$flags
  expect_true("media 2 is a link with a `file:` path: uploads/files/re-minard.html" %in% f)
  expect_match(f, 'unbalanced quote in description: ...Moscow (called "the best',
               fixed = TRUE, all = FALSE)
})

test_that("quotes: a straight quote pairs with any closing quote; '' and `` as in TeX", {
  u <- milestoneR:::.unbalanced_quote
  for (ok in c('a "b" c', "a \"b'' c", "``b'' c", "Gunter's scale", "no quotes",
               "a \u201cb\u201d c", "a \"b\u201d c"))
    expect_true(is.na(u(ok)), info = ok)
  expect_equal(u('called "the best'), 8)
  expect_equal(u("x'' y"), 2)
  expect_equal(u('"a" "b'), 5)
  expect_equal(u("``a ``b''"), 1)
  # in the YAML text too, and not in BibTeX entries
  l <- sub("^tag: .*", "tag: 'Bar chart, \"line graph'", playfair_lines())
  r <- milestone_record("1786Playfair", dir = one_file_dir(l))
  expect_match(r$flags, "unbalanced quote in tag", all = FALSE)
})

test_that("flags in the package data: only the expected kinds", {
  # Known problems in the data (2026-12-20): 70 milestones without an image, 29 without a
  # location, 6 without an `added` date, LaTeX in 5 references, an unbalanced quote in 2
  # descriptions (1869Minard, 1939Bush) and 4 links with a file path (1844Minard,
  # 1854Guerry, 1869Minard, 1885Levasseur). A new kind of flag means a new problem.
  skip_on_cran()
  fl <- unlist(lapply(milestone()$mid, function(id) milestone_record(id)$flags))
  kinds <- sub("^(LaTeX markup in reference|unbalanced quote in description).*", "\\1", fl)
  kinds <- sub("^media [0-9]+ is a link.*", "media N is a link", kinds)
  expect_setequal(unique(kinds), c("no image", "no location", "no `added` date",
                                   "LaTeX markup in reference",
                                   "unbalanced quote in description", "media N is a link"))
})

test_that("a record from a YAML folder matches the package data", {
  for (x in list(80, "1701Halley", "550BCMiletus", "90Ptolemy", "1600sUnknown")) {
    a <- milestone_record(x)
    b <- milestone_record(x, dir = rec_dir)
    a$source <- b$source <- NULL
    expect_equal(b, a, ignore_attr = TRUE, info = as.character(x))
  }
  expect_match(milestone_record(80, dir = rec_dir)$source, "1786Playfair.yaml$")
})

test_that("from a YAML folder, problems in the file are flagged, not errors", {
  l <- playfair_lines()
  l <- sub("Playfair, William", "Playfair, Willliam", l, fixed = TRUE)
  l <- sub("  - bar chart", "  - bar charts", l, fixed = TRUE)
  l <- sub("  - Playfair:1786", "  - Playfair:1787", l, fixed = TRUE)
  l <- sub("^aspect: .*", "aspect: Statistics", l)
  l <- sub("^added: .*", "added: 17/07/2008", l)
  l <- l[!grepl("^modified:", l)]
  l <- sub("^description: .*", "description: Bar chart, line graphs &amp; more", l)
  l <- sub("^status: .*", "status: pending", l)
  r <- milestone_record("1786Playfair", dir = one_file_dir(l))
  for (f in c("unknown author 'Playfair, Willliam'", "unknown keyword 'bar charts'",
              "unknown reference 'Playfair:1787'", "unknown aspect 'Statistics'",
              "`added` date can't be read: '17/07/2008'", "no `modified` date",
              "HTML entity in description: &amp;",
              "status 'pending' is not draft or published"))
    expect_true(f %in% r$flags, info = f)
  # the unknown keys are still shown, as written
  expect_equal(r$authors, "Playfair, Willliam")
})

test_that("from a YAML folder: a misnamed file is found by its slug or id, and flagged", {
  d <- one_file_dir(playfair_lines(), name = "Playfair-old.yaml")
  r <- milestone_record("1786Playfair", dir = d)
  expect_match(r$source, "Playfair-old.yaml$")
  expect_match(r$flags, "file name Playfair-old.yaml does not match the slug", all = FALSE)
  expect_equal(milestone_record(80, dir = d)$slug, "1786Playfair")
})

test_that("from a YAML folder: credit for contributors", {
  l <- c(playfair_lines(),
         "nomination: https://github.com/friendly/milestoneR/issues/99",
         "contributors:",
         "  - name: Ada Lovelace",
         "    role: nominated",
         "  - name: Charles Babbage")
  r <- milestone_record("1786Playfair", dir = one_file_dir(l))
  expect_equal(r$contributors$name, c("Ada Lovelace", "Charles Babbage"))
  expect_equal(r$contributors$role, c("nominated", NA))
  expect_equal(r$nomination, "https://github.com/friendly/milestoneR/issues/99")
  out <- capture.output(print(r))
  expect_match(out, "Ada Lovelace (nominated); Charles Babbage", fixed = TRUE, all = FALSE)
})

test_that("errors: not found (with a suggestion), and not one milestone", {
  expect_error(milestone_record("1786Playfare"), "Did you mean '1786Playfair'")
  expect_error(milestone_record(99999), "No milestone with id 99999")
  expect_error(milestone_record("1786Playfare", dir = rec_dir), "Did you mean")
  expect_error(milestone_record(c(80, 89)), "one milestone id")
  expect_error(milestone_record(NA), "one milestone id")
  expect_error(milestone_record(TRUE), "one milestone id")
  expect_error(milestone_record(80, dir = tempfile()), "No `milestones` folder")
})

test_that("print() fits one screen; full = TRUE shows everything", {
  r <- milestone_record("1786Playfair")
  expect_output(out <- print(r), "1786Playfair (id 80)", fixed = TRUE)
  expect_identical(out, r)
  # Playfair's 1801 pie chart, with five media items
  long <- milestone_record(89)
  n_short <- length(capture.output(print(long)))
  expect_lte(n_short, 35)
  r$media <- rbind(r$media, r$media, r$media)
  short <- capture.output(print(r))
  expect_match(short, "... and 6 more", fixed = TRUE, all = FALSE)
  full <- capture.output(print(r, full = TRUE))
  expect_false(any(grepl("and 6 more", full, fixed = TRUE)))
  expect_match(full, "^  12\\. ", all = FALSE)
})

test_that("snapshot: print() of a record", {
  expect_snapshot(print(milestone_record("1786Playfair")))
  expect_snapshot(print(milestone_record("550BCMiletus")))
})
