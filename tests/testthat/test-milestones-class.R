# the milestones class: print(), summary(), plot()

test_that("milestone() and search_*(output = 'data') return class milestones", {
  ms <- milestone()
  expect_s3_class(ms, c("milestones", "tbl_df", "tbl", "data.frame"), exact = TRUE)
  expect_s3_class(search_milestones("pie", output = "data"), "milestones")
  expect_s3_class(search_keywords("map", output = "data"), "milestones")
  expect_s3_class(search_authors("Playfair", output = "data"), "milestones")
  expect_s3_class(suppressMessages(search_authors("Nonesuch", output = "data")),
                  "milestones")
  # the class stays when rows are subset, once only
  expect_s3_class(ms[1:3, ], "milestones")
  expect_s3_class(subset(ms, date_from_numeric < 0), "milestones")
  expect_equal(sum(class(milestoneR:::.as_milestones(ms)) == "milestones"), 1)
  # and the data are as before
  expect_equal(as.data.frame(ms), as.data.frame(milestoneR:::.get.mstone()))
})

test_that("print(): header, one line per milestone, footer", {
  ms <- milestone()
  out <- capture.output(print(ms, n = 3, width = 60))
  expect_length(out, 5)
  expect_match(out[1], "^# \\d+ milestones, 11710 BC to \\d{4}$")
  expect_match(out[2], "^  1  6200 BC  Oldest known map")
  expect_match(out[5], "^# \\.\\.\\. and \\d+ more\\. Full entries: print_milestone")
  expect_true(all(nchar(out[2:4]) <= 60))
  capture.output(vis <- withVisible(print(ms, n = 1)))
  expect_false(vis$visible)
  expect_equal(capture.output(print(ms[0, ])), "# 0 milestones")
  # n = Inf lists them all, with no "more"
  expect_length(capture.output(print(ms, n = Inf)), nrow(ms) + 2)
  # without the needed columns: printed as the tibble it is
  expect_match(capture.output(print(ms[, c("mid", "slug")]))[1], "A tibble")
})

test_that("snapshot: print() of a few milestones", {
  expect_snapshot(print(milestone()[milestone()$mid %in% c(1, 80, 89), ], width = 70))
})

test_that("summary(): counts by epoch, subject, aspect, region", {
  ms <- milestone()
  s <- summary(ms)
  expect_s3_class(s, "summary.milestones")
  expect_equal(s$n, nrow(ms))
  expect_equal(s$range, range(ms$date_from_numeric))
  expect_named(s$counts, c("epoch", "subject", "aspect", "region"))
  expect_equal(sum(s$counts$epoch), nrow(ms))
  expect_equal(names(s$counts$epoch), define_epochs(extend = TRUE)$label)
  expect_equal(sum(s$counts$region), nrow(ms))
  expect_equal(sum(s$counts$subject), nrow(milestone_dates(by = "subject", from = -Inf)))
  out <- capture.output(print(s))
  expect_match(out[1], "^# \\d+ milestones")
  expect_true(any(out == "By epoch:"))
  expect_error(summary(ms[, c("mid", "slug")]), "date_from_numeric")
})

test_that("plot() is plot_milestone()", {
  ms <- milestone()
  p <- plot(ms, by = "subject", type = "dots")
  expect_true(ggplot2::is_ggplot(p))
  expect_equal(p$labels$title, "Milestones by subject")
})

test_that(".format_year(): BC and AD", {
  expect_equal(milestoneR:::.format_year(c(-6200, 0, 1786, NA)),
               c("6200 BC", "0", "1786", "?"))
})
