# define_epochs(), epoch_boundaries(), get_epoch()

test_that("default epochs: 8 epochs from 1500 to 2000", {
  e <- define_epochs()
  expect_s3_class(e, "data.frame")
  expect_named(e, c("epoch_id", "start", "end", "label", "midpoint", "description"))
  expect_equal(nrow(e), 8)
  expect_equal(e$start, c(1500, 1600, 1700, 1800, 1850, 1900, 1950, 1975))
  expect_equal(e$end, c(e$start[-1], 2000))
  expect_equal(e$midpoint, (e$start + e$end) / 2)
  expect_equal(e$label[c(1, 5, 8)],
               c("Early maps & diagrams", "Golden Age", "Hi-Dim Vis"))
})

test_that("extend = TRUE adds an epoch before 1500 and one after 2000", {
  e <- define_epochs(extend = TRUE)
  expect_equal(nrow(e), 10)
  expect_equal(e$label[c(1, 10)], c("Prehistory", "Digital Age"))
  expect_equal(e$start[2], 1500)
  expect_equal(e$start[10], 2000)
})

test_that("custom epochs", {
  e <- define_epochs(breaks = c(1600, 1800, 1900), labels = c("A", "B"),
                     style = "custom")
  expect_equal(nrow(e), 2)
  expect_equal(e$start, c(1600, 1800))
  expect_equal(e$end, c(1800, 1900))
  expect_equal(e$label, c("A", "B"))
})

test_that("bad custom epochs give errors", {
  expect_error(define_epochs(breaks = c(1600, 1800, 1900), style = "custom"),
               "both 'breaks' and 'labels'")
  expect_error(define_epochs(breaks = c(1600, 1800, 1900), labels = "A",
                             style = "custom"),
               "one less than")
  expect_error(define_epochs(breaks = c(1900, 1800, 1600), labels = c("A", "B"),
                             style = "custom"),
               "ascending")
})

test_that("epoch_boundaries() gives the starts and the last end", {
  e <- define_epochs()
  expect_equal(epoch_boundaries(e), c(e$start, e$end[nrow(e)]))
})

test_that("get_epoch(): a year at a boundary belongs to the epoch that starts there", {
  # The bug fixed in 0.4.1.
  e <- define_epochs()
  expect_equal(get_epoch(e$start, e), e$label)
  expect_equal(get_epoch(e$start, e, label = FALSE), e$epoch_id)
})

test_that("get_epoch(): years inside epochs", {
  e <- define_epochs()
  expect_equal(get_epoch(c(1550, 1599, 1786, 1869, 1999), e),
               c("Early maps & diagrams", "Early maps & diagrams",
                 "New graphic forms", "Golden Age", "Hi-Dim Vis"))
})

test_that("get_epoch(): years outside the epochs, and NA, give NA", {
  e <- define_epochs()
  expect_equal(get_epoch(c(1499, -500, 2001, NA), e), rep(NA_character_, 4))
  expect_equal(get_epoch(c(1499, NA), e, label = FALSE), rep(NA_integer_, 2))
})

test_that("get_epoch() works for every milestone with extend = TRUE", {
  e <- define_epochs(extend = TRUE)
  years <- milestone()$date_from_numeric
  ep <- get_epoch(years, e)
  expect_length(ep, length(years))
  expect_false(anyNA(ep))
})

test_that("get_epoch() includes the end year of the last epoch", {
  skip("Open question (dev/tests.md): get_epoch(2000, define_epochs()) is NA")
  e <- define_epochs()
  expect_equal(get_epoch(2000, e), "Hi-Dim Vis")
})
