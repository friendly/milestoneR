# search_milestones(), search_keywords(), search_authors()

slug_of <- function(mids) {
  m <- milestone()
  m$slug[match(mids, m$mid)]
}

test_that("search_milestones() finds a known milestone", {
  mids <- search_milestones("contour")
  expect_type(mids, "double")
  expect_true(53 %in% mids)
  expect_true("1701Halley" %in% slug_of(mids))
})

test_that("search_milestones(): fields", {
  # "1701" is in date_from, not in the default fields
  expect_equal(search_milestones("1701", fields = "date_from"), 53)
  expect_error(search_milestones("x", fields = "nonesuch"), "Invalid field")
  # More fields give at least the same matches
  some <- search_milestones("map", fields = "tag")
  more <- search_milestones("map", fields = c("tag", "description"))
  expect_true(all(some %in% more))
})

test_that("search_milestones(): ignore.case, and no matches", {
  expect_equal(search_milestones("CONTOUR"), search_milestones("contour"))
  expect_message(none <- search_milestones("CONTOUR", ignore.case = FALSE),
                 "No milestones found")
  expect_length(none, 0)
  expect_message(none <- search_milestones("zzzqqq", output = "data"),
                 "No milestones found")
  expect_equal(nrow(none), 0)
  expect_named(none, names(milestone()))
})

test_that("search_milestones(): output = 'data' and 'print'", {
  mids <- search_milestones("contour")
  d <- search_milestones("contour", output = "data")
  expect_equal(d$mid, mids)
  expect_named(d, names(milestone()))
  expect_output(search_milestones("contour", output = "print"), "Halley")
})

test_that("search_keywords() finds known milestones", {
  mids <- search_keywords("contour")
  expect_setequal(slug_of(mids), c("1701Halley", "1752Buache", "1795Pouchet",
                                   "1843Lalanne", "1874Vauthier"))
  expect_true(all(mids %in% get_milestone_keywords(mids)$mid))
  d <- search_keywords("contour", output = "data")
  expect_setequal(d$mid, mids)
  expect_message(none <- search_keywords("zzzqqq"), "No milestones found")
  expect_length(none, 0)
})

test_that("search_authors() finds known milestones", {
  mids <- search_authors("Playfair")
  expect_setequal(slug_of(mids), c("1786Playfair", "1801Playfair"))
  d <- search_authors("Playfair", output = "data")
  expect_setequal(d$mid, mids)
  # Each milestone found has an author who matches
  expect_true(all(grepl("Playfair", get_milestone_authors(mids)$lname)))
})

test_that("search_authors(): name_fields, ignore.case, and no matches", {
  expect_true(length(search_authors("William", name_fields = "givennames")) > 0)
  expect_message(none <- search_authors("William", name_fields = "lname"),
                 "No authors found")
  expect_length(none, 0)
  expect_error(search_authors("x", name_fields = "nonesuch"), "Invalid name_fields")
  expect_message(none <- search_authors("playfair", ignore.case = FALSE),
                 "No authors found")
  expect_length(none, 0)
})
