# get_milestone_*(): the authors, references, media, keywords, subjects and aspects of
# milestones. Fixture: Halley's 1701 contour map, mid 53.

test_that("authors of a milestone", {
  a <- get_milestone_authors(53)
  expect_s3_class(a, "data.frame")
  expect_equal(a$mid, 53)
  expect_equal(a$lname, "Halley")
  expect_true(all(names(authors()) %in% names(a)))
})

test_that("references of a milestone", {
  r <- get_milestone_references(53)
  expect_equal(r$mid, c(53, 53))
  expect_equal(r$rid, c(290, 365))
  expect_true(all(names(reference()) %in% names(r)))
  # rid 365 is Abbott's Flatland (1884): a wrong link? (issues/TASKS.md, Data)
})

test_that("media, keywords, subjects and aspects of a milestone", {
  expect_equal(nrow(get_milestone_media(53)), 4)
  expect_setequal(get_milestone_keywords(53)$keyword, c("contour map", "isogonic"))
  expect_equal(get_milestone_subjects(53)$subject, "Physical")
  expect_equal(get_milestone_aspects(53)$aspect, "Statistics & Graphics")
})

test_that("several milestones at once, ordered by mid", {
  mids <- c(89, 53, 80)
  for (f in list(get_milestone_authors, get_milestone_references, get_milestone_media,
                 get_milestone_keywords, get_milestone_subjects,
                 get_milestone_aspects)) {
    res <- f(mids)
    expect_setequal(unique(res$mid), mids)
    expect_false(is.unsorted(res$mid))
  }
})

test_that("results agree with the link tables", {
  mids <- milestone()$mid
  expect_equal(nrow(get_milestone_keywords(mids)), nrow(milestone2keyword()))
  expect_equal(nrow(get_milestone_references(mids)),
               sum(milestone2reference()$mid %in% mids))
  expect_equal(nrow(get_milestone_media(mids)),
               sum(mediaitem()$mid %in% mids, na.rm = TRUE))
})

test_that("a milestone with nothing linked, or one that doesn't exist, gives no rows", {
  # mid 27 has no media; mid 1 has no references; mid 10 has no keywords.
  expect_equal(nrow(get_milestone_media(27)), 0)
  expect_equal(nrow(get_milestone_references(1)), 0)
  expect_equal(nrow(get_milestone_keywords(10)), 0)
  # mid 9999 doesn't exist
  for (f in list(get_milestone_authors, get_milestone_references, get_milestone_media,
                 get_milestone_keywords, get_milestone_subjects,
                 get_milestone_aspects)) {
    expect_equal(nrow(f(9999)), 0)
  }
})
