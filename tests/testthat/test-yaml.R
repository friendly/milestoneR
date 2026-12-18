# export_milestones_yaml() and read_milestones_yaml(): the round trip.
#
# Adapted from dev/check-yaml-roundtrip.R. Exporting and reading back must reproduce every
# table, apart from the cleaning documented in ?export_milestones_yaml: CRLF and trailing
# white space, ISO dates, cleaned lname, de-duplicated link rows, links to missing authors
# and vocabulary ids dropped, and miid renumbered.

# Warnings that export may give for known data problems (dev/data-fixes.md), as regular
# expressions. None since the fixes in data-raw/fix-data.R (2026-12-09); any warning now
# means a new problem, and the test fails.
known_export_warnings <- character(0)

# Export to a temporary folder, once for the whole file, recording the warnings.
yaml_dir <- file.path(tempdir(), "test-milestones-yaml")
unlink(yaml_dir, recursive = TRUE)
export_warnings <- character()
yaml_files <- withCallingHandlers(
  export_milestones_yaml(yaml_dir, quiet = TRUE),
  warning = function(w) {
    export_warnings <<- c(export_warnings, conditionMessage(w))
    invokeRestart("muffleWarning")
  }
)
tabs <- read_milestones_yaml(yaml_dir)

# Helpers, as in dev/check-yaml-roundtrip.R
orig <- function(name) as.data.frame(.ms_data(name))
clean_df <- function(x) {
  x[] <- lapply(x, .clean_txt)
  rownames(x) <- NULL
  x
}
sort_by <- function(x, ...) {
  x <- x[do.call(order, list(...)), , drop = FALSE]
  rownames(x) <- NULL
  x
}
dedup <- function(x, cols) x[!duplicated(x[, cols]), , drop = FALSE]
expect_same_table <- function(new, old, ignore = character(0), info = NULL) {
  new <- clean_df(new[setdiff(names(new), ignore)])
  old <- clean_df(old[setdiff(names(old), ignore)])
  expect_equal(new, old, ignore_attr = TRUE, info = info)
}

test_that("export writes one file per milestone, plus three shared files", {
  expect_true(all(file.exists(yaml_files)))
  expect_length(list.files(file.path(yaml_dir, "milestones"), "\\.yaml$"),
                nrow(milestone()))
  expect_true(all(file.exists(file.path(yaml_dir, c("authors.yaml", "references.yaml",
                                                    "vocabulary.yaml")))))
})

test_that("export warns only about the known data problems", {
  known <- vapply(export_warnings, function(w)
    any(vapply(known_export_warnings, grepl, logical(1), x = w)), logical(1))
  expect_equal(unname(export_warnings[!known]), character(0))
})

test_that("export refuses to overwrite unless asked", {
  expect_error(export_milestones_yaml(yaml_dir, quiet = TRUE), "overwrite = TRUE")
})

test_that("export with overwrite = TRUE removes milestone files no longer in the data", {
  # e.g. the file left under the old slug when a slug changes
  dir3 <- file.path(tempdir(), "test-milestones-yaml-3")
  unlink(dir3, recursive = TRUE)
  on.exit(unlink(dir3, recursive = TRUE))
  dir.create(file.path(dir3, "milestones"), recursive = TRUE)
  file.copy(file.path(yaml_dir, "milestones", "1786Playfair.yaml"),
            file.path(dir3, "milestones", "1786OldSlug.yaml"))
  expect_message(export_milestones_yaml(dir3, overwrite = TRUE),
                 "Removed 1 milestone file.*1786OldSlug.yaml")
  expect_false(file.exists(file.path(dir3, "milestones", "1786OldSlug.yaml")))
  expect_length(list.files(file.path(dir3, "milestones")), nrow(milestone()))
})

test_that("read gives the 12 tables, with the columns of the package data, plus contributor", {
  pkg_tabs <- c("milestone", "author", "reference", "mediaitem",
                "keyword", "aspect", "subject", "milestone2author",
                "milestone2keyword", "milestone2reference",
                "milestone2aspect", "milestone2subject")
  expect_setequal(names(tabs), c(pkg_tabs, "contributor"))
  for (tab in pkg_tabs) {
    expect_setequal(names(tabs[[tab]]), names(orig(tab)))
  }
  # no credits in the exported data: an empty table, with its columns
  expect_equal(nrow(tabs$contributor), 0)
  expect_named(tabs$contributor,
               c("mid", "slug", "name", "affiliation", "github", "role", "nomination"))
})

test_that("contributors and the nomination are read from a milestone file", {
  dir4 <- file.path(tempdir(), "test-milestones-yaml-4")
  unlink(dir4, recursive = TRUE)
  on.exit(unlink(dir4, recursive = TRUE))
  dir.create(file.path(dir4, "milestones"), recursive = TRUE)
  file.copy(file.path(yaml_dir, c("authors.yaml", "references.yaml", "vocabulary.yaml")), dir4)
  f <- file.path(yaml_dir, "milestones", "1786Playfair.yaml")
  rec <- yaml::read_yaml(f, fileEncoding = "UTF-8")
  rec$nomination <- "https://github.com/friendly/milestoneR/issues/99"
  rec$contributors <- list(list(name = "Ada Tester", github = "atester", role = "nominated"),
                           list(name = "Bo Tester", role = "images"))
  yaml::write_yaml(rec, file.path(dir4, "milestones", "1786Playfair.yaml"),
                   fileEncoding = "UTF-8")

  ctb <- read_milestones_yaml(dir4)$contributor
  expect_equal(ctb$name, c("Ada Tester", "Bo Tester"))
  expect_equal(ctb$slug, rep("1786Playfair", 2))
  expect_equal(ctb$role, c("nominated", "images"))
  expect_equal(ctb$github, c("atester", NA))
  expect_equal(unique(ctb$nomination), "https://github.com/friendly/milestoneR/issues/99")

  # a contributor needs a name
  rec$contributors <- list(list(role = "images"))
  yaml::write_yaml(rec, file.path(dir4, "milestones", "1786Playfair.yaml"),
                   fileEncoding = "UTF-8")
  expect_error(read_milestones_yaml(dir4), "contributor without a `name`")
})

test_that("round trip: milestone, author, reference and the vocabularies", {
  # milestone: dates were m/d/yy, are now Date
  m <- sort_by(orig("milestone"), orig("milestone")$mid)
  m$add_date <- as.Date(m$add_date, "%m/%d/%y")
  m$modified_date <- as.Date(m$modified_date, "%m/%d/%y")
  expect_same_table(tabs$milestone, m, info = "milestone")

  # author: lname had HTML entities; lnames is the cleaned version
  a <- sort_by(orig("author"), orig("author")$aid)
  a$lname <- a$lnames
  expect_same_table(tabs$author, a, info = "author")

  expect_same_table(tabs$reference, sort_by(orig("reference"), orig("reference")$rid),
                    info = "reference")

  for (v in c("keyword", "aspect", "subject")) {
    o <- orig(v)
    expect_same_table(tabs[[v]], sort_by(o, o[[1]]), info = v)
  }
})

test_that("round trip: link tables, without duplicates and orphan links", {
  o <- orig("milestone2author")
  o <- dedup(o[o$aid %in% orig("author")$aid, ], c("mid", "aid"))
  expect_same_table(tabs$milestone2author, sort_by(o, o$mid), info = "milestone2author")

  for (v in c("keyword", "reference", "aspect", "subject")) {
    nm <- paste0("milestone2", v)
    o <- dedup(orig(nm), names(orig(nm))[1:2])
    o <- o[o[[2]] %in% orig(v)[[1]], ]
    # within a milestone, the original row order is kept
    expect_same_table(tabs[[nm]], sort_by(o, o$mid, seq_len(nrow(o))), info = nm)
  }
})

test_that("round trip: media items, apart from miid", {
  o <- orig("mediaitem")
  o <- sort_by(o, o$mid, o$miid)
  o$source <- as.character(o$source)
  n <- sort_by(tabs$mediaitem, tabs$mediaitem$mid, tabs$mediaitem$miid)
  expect_same_table(n, o, ignore = "miid", info = "mediaitem")
})

test_that("export is reproducible: a second export writes the same files", {
  # Matters because the YAML files are meant to be kept under version control: an export
  # that changes nothing in the data must not change the files.
  dir2 <- file.path(tempdir(), "test-milestones-yaml-2")
  unlink(dir2, recursive = TRUE)
  on.exit(unlink(dir2, recursive = TRUE))
  suppressWarnings(export_milestones_yaml(dir2, quiet = TRUE))
  f <- list.files(yaml_dir, recursive = TRUE)
  expect_equal(list.files(dir2, recursive = TRUE), f)
  same <- vapply(f, function(x) {
    identical(readLines(file.path(dir2, x), encoding = "UTF-8"),
              readLines(file.path(yaml_dir, x), encoding = "UTF-8"))
  }, logical(1))
  expect_equal(names(same)[!same], character(0))
})

test_that("data-raw/yaml/ in the source tree agrees with the package data", {
  # data-raw/ is not in the built package, so this runs only in the source tree
  # (devtools::test()), not in R CMD check.
  src <- test_path("..", "..", "data-raw", "yaml")
  skip_if_not(dir.exists(src), "data-raw/yaml/ not found (not the source tree)")
  committed <- read_milestones_yaml(src)
  for (tab in names(tabs)) {
    expect_equal(committed[[tab]], tabs[[tab]], info = tab)
  }
})
