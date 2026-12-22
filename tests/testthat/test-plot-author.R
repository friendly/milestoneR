# plot_author() and its helpers

build <- function(p) suppressMessages(ggplot2::ggplot_build(p))
layer_data_of <- function(p, geom) {
  b <- build(p)
  i <- which(vapply(p$layers, function(l) inherits(l$geom, geom), logical(1)))
  do.call(rbind, lapply(i, function(k) b$data[[k]][, c("x", "y", "PANEL")]))
}

test_that(".short_name(): family name and initials", {
  expect_equal(milestoneR:::.short_name(c("Playfair, William", "Minard, Charles Joseph",
                                          "Hipparchus", "Fourcroy, Charles de",
                                          "Tukey, John W.")),
               c("Playfair, W.", "Minard, C. J.", "Hipparchus", "Fourcroy, C. de",
                 "Tukey, J. W."))
})

test_that(".lifespan_rows(): packed lives don't overlap; unpacked one per row", {
  rows <- milestoneR:::.lifespan_rows
  left <- c(1700, 1710, 1760, 1770, 1800)
  right <- c(1750, 1790, 1800, 1830, 1850)
  g <- factor(rep("All", 5))
  r <- rows(left, right, g, pack = TRUE, gap = 1)
  for (k in unique(r)) {
    i <- which(r == k); i <- i[order(left[i])]
    if (length(i) > 1) expect_true(all(right[i[-length(i)]] + 1 <= left[i[-1]]))
  }
  expect_equal(r, c(3, 2, 3, 1, 2))   # 1760 fits after 1750; 1800 after 1790
  expect_equal(sort(rows(left, right, g, pack = FALSE, gap = 1)), 1:5)
  expect_equal(rows(left, right, g, pack = FALSE, gap = 1)[1], 5)  # first born on top
  # unpacked: by birth, not by where the name starts
  expect_equal(rows(c(1735, 1733), c(1823, 1804), g[1:2], pack = FALSE, gap = 1,
                    birth = c(1759, 1733)), c(1, 2))
})

test_that("plot_author(): the three types build", {
  for (type in c("lifespans", "distribution", "age")) {
    p <- suppressMessages(plot_author(type = type))
    expect_s3_class(p, "ggplot")
    expect_no_error(build(p))
  }
  expect_no_error(build(suppressMessages(plot_author(by = "region"))))
  expect_no_error(build(suppressMessages(plot_author(by = "subject", type = "age"))))
  expect_no_error(build(suppressMessages(plot_author(by = "region",
                                                     type = "distribution"))))
})

test_that("plot_author(type = 'lifespans'): a line per author, milestones on them", {
  au <- as.data.frame(authors())
  ids <- au$aid[au$lname %in% c("Playfair", "Minard", "Nightingale", "Tufte")]
  p <- suppressMessages(plot_author(ids, pack = FALSE, epochs = NULL))
  segs <- layer_data_of(p, "GeomSegment")
  expect_equal(nrow(segs), 4)
  pts <- layer_data_of(p, "GeomPoint")
  expect_true(all(c(1786, 1801, 1869) %in% pts$x))
  # Tufte, still living, has an arrow to the end
  living <- p$layers[[which(vapply(p$layers, function(l)
    inherits(l$geom, "GeomSegment") && !is.null(l$geom_params$arrow), logical(1)))]]
  expect_equal(nrow(living$data), 1)
  expect_equal(living$data$end, as.numeric(format(Sys.Date(), "%Y")))
  # without names or milestones
  p2 <- suppressMessages(plot_author(ids, labels = FALSE, milestones = FALSE,
                                     epochs = NULL))
  expect_false(any(vapply(p2$layers, function(l)
    inherits(l$geom, "GeomText") || inherits(l$geom, "GeomPoint"), logical(1))))
})

test_that("plot_author(): who is left out, and why", {
  expect_message(plot_author(), "authors not shown")
  msgs <- capture_messages(plot_author(by = "region"))
  expect_match(msgs, "authors not shown", all = FALSE)
  expect_match(msgs, "with no region not shown", all = FALSE)
  d <- author_dates()
  p <- suppressMessages(plot_author(d, type = "distribution"))
  expect_false(any(p$data$living))
  expect_true(all(!is.na(p$data$lifespan)))
  expect_error(plot_author(from = 2000, to = 1900), "before `to`")
  au <- as.data.frame(authors())
  expect_error(suppressMessages(plot_author(au$aid[au$lname == "Cleveland"])),
               "no authors to plot")
})

test_that("plot_author(type = 'age'): ages, and milestones after death", {
  a <- milestoneR:::.author_ages(author_dates(), c(1500, 2026))
  pf <- a[a$name == "Playfair, William", ]
  expect_equal(pf$age, c(1786, 1801) - 1759)
  expect_true(a$after_death[a$name == "Bayes, Thomas"])
  p <- suppressMessages(plot_author(type = "age"))
  expect_equal(p$labels$caption, "Open circles: published after the author's death")
})

test_that("plot_author(): epoch names only in the top panel when faceted", {
  p <- suppressMessages(plot_author(by = "region"))
  b <- build(p)
  txt <- which(vapply(p$layers, function(l) inherits(l$geom, "GeomText") &&
                        isTRUE(is.infinite(l$data$y)), logical(1)))
  expect_length(txt, 8)
  expect_true(all(vapply(txt, function(k) all(b$data[[k]]$PANEL == 1), logical(1))))
})
