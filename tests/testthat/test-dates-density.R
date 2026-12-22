# milestone_dates(), milestone_region(), milestone_density()

# integral over the grid, by the trapezoid rule
integral <- function(x, y) sum(diff(x) * (head(y, -1) + tail(y, -1)) / 2)

test_that("milestone_dates(): one group by default, dates from 1500", {
  ms <- milestone()
  d <- milestone_dates()
  expect_named(d, c("mid", "year", "group"))
  expect_equal(levels(d$group), "All")
  expect_true(all(d$year >= 1500))
  expect_equal(nrow(d), sum(ms$date_from_numeric >= 1500, na.rm = TRUE))
  expect_false(anyDuplicated(d$mid) > 0)
  expect_equal(attr(d, "range"), c(from = 1500, to = max(d$year)))
  expect_equal(attr(d, "by"), "All milestones")
})

test_that("milestone_dates(): from, to and -Inf", {
  d <- milestone_dates(from = 1800, to = 1900)
  expect_true(all(d$year >= 1800 & d$year <= 1900))
  expect_equal(attr(d, "range"), c(from = 1800, to = 1900))
  d_all <- milestone_dates(from = -Inf)
  expect_equal(nrow(d_all), sum(!is.na(milestone()$date_from_numeric)))
  expect_equal(attr(d_all, "range")[["from"]], min(d_all$year))
})

test_that("milestone_dates(): by subject and aspect, levels in a fixed order", {
  s <- milestone_dates(by = "subject")
  expect_equal(levels(s$group), c("Physical", "Mathematical", "Human", "Other"))
  expect_false(anyNA(s$group))
  # duplicate link rows are dropped: one row per milestone and subject
  expect_false(anyDuplicated(s[, c("mid", "group")]) > 0)
  a <- milestone_dates(by = "aspect")
  expect_equal(levels(a$group),
               c("Cartography", "Statistics & Graphics", "Technology", "Other"))
  expect_false(anyDuplicated(a[, c("mid", "group")]) > 0)
  expect_equal(attr(a, "by"), "Aspect")
  # every milestone with a link and a date from 1500 on is there
  m2s <- milestone2subject()
  ms <- milestone()
  expect_setequal(unique(s$mid),
                  intersect(m2s$mid, ms$mid[ms$date_from_numeric >= 1500]))
})

test_that("milestone_dates(): a subset of milestones, by data frame or by mids", {
  ms <- milestone()
  sub <- ms[ms$date_from_numeric >= 1800 & ms$date_from_numeric < 1850, ]
  d1 <- milestone_dates(sub, by = "subject")
  d2 <- milestone_dates(sub$mid, by = "subject")
  expect_equal(d1, d2)
  expect_true(all(d1$mid %in% sub$mid))
  expect_error(milestone_dates(c(1, 99999)), "Unknown milestone ids")
  expect_error(milestone_dates("Playfair"), "data frame of milestones")
  expect_error(milestone_dates(data.frame(mid = 1)), "date_from_numeric")
})

test_that("milestone_dates(): by a column, a vector, or a list of mids", {
  ms <- milestone()
  ms$century <- floor(ms$date_from_numeric / 100) + 1
  d <- milestone_dates(ms, by = "century")
  expect_equal(attr(d, "by"), "century")
  expect_true(all(as.numeric(as.character(d$group)) == floor(d$year / 100) + 1))

  v <- ifelse(ms$date_from_numeric < 1900, "early", "late")
  d <- milestone_dates(ms, by = v)
  expect_setequal(levels(d$group), c("early", "late"))
  expect_error(milestone_dates(ms, by = v[-1]), "one value for each")
  expect_error(milestone_dates(ms, by = "nonesuch"), "is not \"subject\"")

  d <- milestone_dates(by = list(A = c(54, 61, 70), B = c(61, 200)))
  expect_equal(levels(d$group), c("A", "B"))
  expect_equal(sum(d$mid == 61), 2)  # in both groups
  expect_error(milestone_dates(by = list(c(54, 61))), "must be named")
})

test_that("milestone_region(): Europe, N. America, Other, NA for no location", {
  x <- data.frame(location = c("London, UK", "Abauntz Cave (Navarra, Spain)", "Boston, USA",
                               "Toronto, Canada", "Beijing, China", NA, ""))
  expect_equal(as.character(milestone_region(x)),
               c("Europe", "Europe", "N. America", "N. America", "Other", NA, NA))
  r <- milestone_region(milestone())
  expect_equal(levels(r), c("Europe", "N. America", "Other"))
  expect_equal(length(r), nrow(milestone()))
  expect_gt(sum(r == "Europe", na.rm = TRUE), sum(r == "N. America", na.rm = TRUE))
  d <- milestone_dates(by = "region")
  expect_equal(levels(d$group), c("Europe", "N. America", "Other"))
  expect_error(milestone_region(data.frame(x = 1)), "location")
})

test_that("milestone_density(): one row per group and year, densities integrate to 1", {
  d <- milestone_dates(by = "subject")
  dens <- milestone_density(d, n_grid = 256)
  expect_named(dens, c("group", "year", "density", "count", "share", "n", "bw"))
  expect_equal(nrow(dens), 4 * 256)
  expect_equal(levels(dens$group), levels(d$group))
  expect_equal(range(dens$year), unname(attr(d, "range")))
  for (g in levels(dens$group)) {
    k <- dens[dens$group == g, ]
    expect_equal(integral(k$year, k$density), 1, tolerance = 0.01)
    expect_equal(integral(k$year, k$count), sum(d$group == g), tolerance = 0.01)
    expect_equal(unique(k$n), sum(d$group == g))
  }
  # shares add to 1 in each year
  expect_equal(as.vector(tapply(dens$share, dens$year, sum)), rep(1, 256))
  expect_true(all(dens$density >= 0))
})

test_that("milestone_density(): common vs. group bandwidths", {
  d <- milestone_dates(by = "subject")
  common <- milestone_density(d)
  expect_length(unique(attr(common, "bw")), 1)
  expect_equal(attr(common, "bw")[[1]], bw.SJ(d$year[!duplicated(d$mid)]))
  by_group <- milestone_density(d, bw_by = "group")
  expect_named(attr(by_group, "bw"), levels(d$group))
  expect_equal(attr(by_group, "bw")[["Mathematical"]],
               bw.SJ(d$year[d$group == "Mathematical"]))
  expect_gt(max(attr(by_group, "bw")) / min(attr(by_group, "bw")), 2)
  # a number, a rule, adjust
  expect_equal(unique(milestone_density(d, bw = 20)$bw), 20)
  expect_equal(unique(milestone_density(d, bw = 20, adjust = 0.5)$bw), 10)
  expect_equal(unique(milestone_density(d, bw = "nrd0")$bw),
               bw.nrd0(d$year[!duplicated(d$mid)]))
  expect_error(milestone_density(d, bw = "silly"), "Unknown bandwidth rule")
  expect_error(milestone_density(d, bw = -1), "positive")
  expect_error(milestone_density(d, adjust = 0), "positive")
})

test_that("milestone_density(): boundary correction keeps the density up at the ends", {
  d <- milestone_dates()
  bounded <- milestone_density(d, bw = 30)
  open <- milestone_density(d, bw = 30, bounds = NA)
  # the uncorrected density falls off at the end; its grid goes past the dates
  expect_gt(max(open$year), max(d$year))
  end <- max(d$year)
  expect_gt(bounded$density[which.min(abs(bounded$year - end))],
            open$density[which.min(abs(open$year - end))])
  expect_error(milestone_density(d, bounds = c(1600, 2000)), "outside `bounds`")
})

test_that("milestone_density(): small groups are left out with a warning", {
  d <- milestone_dates(by = list(A = c(54, 61, 70, 80), B = 200))
  expect_warning(dens <- milestone_density(d), "fewer than two")
  expect_equal(levels(dens$group), "A")
  expect_error(milestone_density(data.frame(x = 1)), "columns `year` and `group`")
})
