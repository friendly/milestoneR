# Data integrity: the 12 tables returned by the accessor functions.
#
# Known problems (dev/data-fixes.md) are listed here, so that these tests pass now but fail on
# any new problem. Remove an entry when its problem is fixed.

known <- list(
  # milestone2author rows whose aid is not in authors()
  missing_aid = c(1, 45),
  # link rows for mids not in milestone() (mid 297, a draft: fixed in data-raw/fix-data.R)
  orphan_mid = numeric(0),
  # link rows that appear twice, by table (mids) (fixed in data-raw/fix-data.R)
  dup_mid = list(),
  # milestones with no aspect
  no_aspect_mid = 202,
  # authors whose birthdate or deathdate year disagrees with lived (most of the wrong
  # dates are 2002-2012: edit timestamps?)
  bad_dates_aid = c(2, 19, 25, 30, 32, 34, 35, 41, 53, 55, 77, 131, 145, 165, 169, 179,
                    197, 202, 214, 215, 216, 286, 292, 294),
  # number of text cells with HTML entities, by table (fixed in data-raw/fix-data.R)
  entities = c(author = 0)
)

tables <- list(
  milestone = milestone(),
  author = authors(),
  reference = reference(),
  keyword = keyword(),
  subject = subject(),
  aspect = aspect(),
  mediaitem = mediaitem(),
  milestone2author = milestone2author(),
  milestone2reference = milestone2reference(),
  milestone2keyword = milestone2keyword(),
  milestone2subject = milestone2subject(),
  milestone2aspect = milestone2aspect()
)

test_that("each table is a data frame with the expected columns", {
  cols <- list(
    milestone = c("mid", "slug", "date_from_numeric", "date_from", "date_to_numeric",
                  "date_to", "tag", "description", "location", "add_date",
                  "modified_date", "status", "note", "extra"),
    author = c("aid", "prefix", "givennames", "lname", "suffix", "lived", "birthdate",
               "birthplace", "birthlat", "birthlong", "deathdate", "deathplace",
               "deathlat", "deathlong", "note", "lnames"),
    reference = c("rid", "type", "author", "title", "journal", "month", "year", "volume",
                  "number", "pages", "publisher", "address", "editor", "booktitle",
                  "bibtexkey", "abstract", "note"),
    keyword = c("kid", "name"),
    subject = c("sid", "name"),
    aspect = c("asid", "name"),
    mediaitem = c("miid", "type", "url", "title", "caption", "source", "mid", "type2"),
    milestone2author = c("mid", "aid"),
    milestone2reference = c("mid", "rid", "extra"),
    milestone2keyword = c("mid", "kid", "keyword"),
    milestone2subject = c("mid", "sid", "subject"),
    milestone2aspect = c("mid", "asid", "aspect")
  )
  for (tab in names(cols)) {
    expect_s3_class(tables[[tab]], "data.frame")
    expect_named(tables[[tab]], cols[[tab]], info = tab)
  }
})

test_that("tables have the expected number of rows", {
  # Update these when the data change on purpose.
  nrows <- c(milestone = 296, author = 269, reference = 353, keyword = 335,
             subject = 4, aspect = 4, mediaitem = 808,
             milestone2author = 336, milestone2reference = 344,
             milestone2keyword = 447, milestone2subject = 296,
             milestone2aspect = 296)
  for (tab in names(nrows)) {
    expect_equal(nrow(tables[[tab]]), nrows[[tab]], info = tab)
  }
})

test_that("primary keys are unique and not missing", {
  keys <- c(milestone = "mid", author = "aid", reference = "rid", keyword = "kid",
            subject = "sid", aspect = "asid", mediaitem = "miid")
  for (tab in names(keys)) {
    id <- tables[[tab]][[keys[[tab]]]]
    expect_false(anyNA(id), info = tab)
    expect_false(anyDuplicated(id) > 0, info = tab)
  }
  expect_false(anyDuplicated(tables$milestone$slug) > 0)
})

test_that("link tables point to existing milestones", {
  mids <- tables$milestone$mid
  for (tab in grep("^milestone2", names(tables), value = TRUE)) {
    orphans <- setdiff(tables[[tab]]$mid, mids)
    expect_in(orphans, known$orphan_mid)
  }
  expect_in(stats::na.omit(tables$mediaitem$mid), mids)
})

test_that("link tables point to existing rows of the linked table", {
  link <- list(
    milestone2author = c("aid", "author"),
    milestone2reference = c("rid", "reference"),
    milestone2keyword = c("kid", "keyword"),
    milestone2subject = c("sid", "subject"),
    milestone2aspect = c("asid", "aspect")
  )
  for (tab in names(link)) {
    key <- link[[tab]][1]
    lt <- tables[[tab]]
    lt <- lt[!lt$mid %in% known$orphan_mid, ]
    missing <- setdiff(lt[[key]], tables[[link[[tab]][2]]][[key]])
    if (tab == "milestone2author") {
      expect_in(missing, known$missing_aid)
    } else {
      expect_length(missing, 0)
    }
  }
})

test_that("link tables have no duplicate rows", {
  for (tab in grep("^milestone2", names(tables), value = TRUE)) {
    lt <- tables[[tab]][, 1:2]
    dup_mid <- unique(lt$mid[duplicated(lt)])
    allowed <- if (tab %in% names(known$dup_mid)) known$dup_mid[[tab]] else numeric(0)
    expect_in(dup_mid, allowed)
  }
})

test_that("every milestone has a subject and an aspect", {
  mids <- tables$milestone$mid
  expect_length(setdiff(mids, tables$milestone2subject$mid), 0)
  expect_in(setdiff(mids, tables$milestone2aspect$mid), known$no_aspect_mid)
})

test_that("milestone dates are numeric and in order", {
  m <- tables$milestone
  expect_type(m$date_from_numeric, "double")
  expect_false(anyNA(m$date_from_numeric))
  expect_true(all(m$date_from_numeric <= m$date_to_numeric, na.rm = TRUE))
  # The earliest milestone is BC; none is in the future.
  expect_true(all(m$date_from_numeric <= as.numeric(format(Sys.Date(), "%Y"))))
})

test_that("text fields have no new HTML entities", {
  count_entities <- function(d) {
    sum(vapply(d, function(x) {
      if (is.character(x)) sum(grepl("&[a-zA-Z]+;", x)) else 0L
    }, numeric(1)))
  }
  for (tab in names(tables)) {
    n <- count_entities(tables[[tab]])
    allowed <- if (tab %in% names(known$entities)) known$entities[[tab]] else 0
    expect_lte(n, allowed, label = paste("entities in", tab))
  }
})

test_that("author birth and death dates agree with lived", {
  a <- tables$author
  year <- function(x) suppressWarnings(as.numeric(substr(x, 1, 4)))
  lived <- strsplit(ifelse(is.na(a$lived), "", a$lived), "-")
  lived_from <- suppressWarnings(as.numeric(vapply(lived, `[`, "", 1)))
  lived_to <- suppressWarnings(as.numeric(vapply(lived, `[`, "", 2)))
  bad <- (!is.na(year(a$birthdate)) & !is.na(lived_from) & year(a$birthdate) != lived_from) |
    (!is.na(year(a$deathdate)) & !is.na(lived_to) & year(a$deathdate) != lived_to)
  expect_in(a$aid[bad], known$bad_dates_aid)
})

test_that("text has no pasted Word settings or garbled (double-encoded) characters", {
  # e.g. "Normal 0 false false false MicrosoftInternetExplorer4"; UTF-8 read as Windows-1252
  bad <- "MicrosoftInternetExplorer|mso-|[\u00c3\u00c5][\u0080-\u00bf\u201a\u201e\u2020]|\u00e2\u20ac"
  for (tab in names(tables)) {
    for (v in names(tables[[tab]])) {
      x <- tables[[tab]][[v]]
      if (is.character(x)) expect_length(grep(bad, x), 0)
    }
  }
})
