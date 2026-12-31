# plot_milestone(), geom_epochs() and their helpers

# build a plot, failing on any warning (e.g. rows removed outside the limits)
build <- function(p) {
  expect_no_warning(b <- ggplot2::ggplot_build(p))
  b
}

test_that("plot_milestone(): each type gives a ggplot that builds without warnings", {
  for (type in c("lines", "density", "dots", "binned", "raincloud", "share")) {
    p <- plot_milestone(by = "subject", type = type)
    expect_true(ggplot2::is_ggplot(p))
    build(p)
  }
  build(plot_milestone())
  build(plot_milestone(by = "aspect", type = "density", scale = "max"))
  # only one milestone since 1700 is from elsewhere (1968Bachi, Israel)
  expect_warning(ggplot2::ggplot_build(plot_milestone(by = "region", from = 1700, epochs = NULL)),
                 "fewer than two milestones: Other")
})

test_that("plot_milestone(): lines are the densities of milestone_density()", {
  d <- milestone_dates(by = "subject")
  p <- plot_milestone(d, type = "lines")
  dens <- milestone_density(d)
  line <- Filter(function(l) inherits(l$geom, "GeomLine"), p$layers)[[1]]
  expect_equal(line$data$y, dens$count)
  p <- plot_milestone(d, type = "lines", scale = "density", bw_by = "group")
  line <- Filter(function(l) inherits(l$geom, "GeomLine"), p$layers)[[1]]
  expect_equal(line$data$y, milestone_density(d, bw_by = "group")$density)
  p <- plot_milestone(d, type = "lines", scale = "max")
  line <- Filter(function(l) inherits(l$geom, "GeomLine"), p$layers)[[1]]
  expect_equal(as.vector(tapply(line$data$y, line$data$group, max)), rep(1, 4))
})

test_that("plot_milestone(): titles, rows, colours", {
  expect_equal(plot_milestone()$labels$title, "Milestones over time")
  expect_equal(plot_milestone(by = "aspect")$labels$title, "Milestones by aspect")
  expect_null(plot_milestone(title = NA)$labels$title)
  expect_equal(plot_milestone(title = "Hi")$labels$title, "Hi")

  # rows labelled with n, in the order of the groups (Physical at the top)
  b <- build(plot_milestone(by = "subject", type = "dots"))
  labs <- b$layout$panel_params[[1]]$y$get_labels()
  expect_match(labs[1], "^Physical\n\\(n = \\d+\\)$")
  expect_match(labs[length(labs)], "^Other\n\\(n = \\d+\\)$")

  cols <- milestoneR:::.group_colours(c("A", "Other", "B"))
  expect_equal(unname(cols), c("#0072B2", "#999999", "#D55E00"))
  expect_equal(milestoneR:::.group_colours(c("A", "B"), c(B = "red", A = "blue")),
               c(A = "blue", B = "red"))
  expect_error(milestoneR:::.group_colours(c("A", "B"), "red"), "1 colours for 2 groups")
  expect_error(milestoneR:::.group_colours(c("A", "B"), c(A = "red")), "No colour")
})

test_that("plot_milestone(): dots are the same each time, and the RNG is untouched", {
  set.seed(42)
  before <- .Random.seed
  p1 <- plot_milestone(by = "aspect", type = "dots")
  expect_identical(.Random.seed, before)
  p2 <- plot_milestone(by = "aspect", type = "dots")
  expect_equal(p1$layers[[length(p1$layers)]]$data$pos,
               p2$layers[[length(p2$layers)]]$data$pos)
})

test_that("plot_milestone(): binned and raincloud keep every milestone", {
  # ggdist's dots reach past the row limits; none may be dropped
  for (type in c("binned", "raincloud")) {
    b <- build(plot_milestone(by = "aspect", type = type))
    dots <- b$data[[which(vapply(b$plot$layers, function(l)
      inherits(l$geom, "GeomDotsinterval"), logical(1)))]]
    expect_equal(nrow(dots), nrow(milestone_dates(by = "aspect")))
  }
})

test_that("plot_milestone(): share areas stack to 1", {
  p <- plot_milestone(by = "subject", type = "share")
  area <- Filter(function(l) inherits(l$geom, "GeomArea"), p$layers)[[1]]
  expect_equal(as.vector(tapply(area$data$share, area$data$year, sum)),
               rep(1, length(unique(area$data$year))))
})

test_that("plot_milestone(): the share plot is faded where milestones are few", {
  has_veil <- function(p) any(vapply(p$layers, function(l) inherits(l$geom, "GeomRect"),
                                     logical(1)))
  p <- plot_milestone(by = "subject", type = "share")
  expect_true(has_veil(p))
  expect_match(p$labels$caption, "^Faded where there are fewer than 5 milestones")
  veil <- Filter(function(l) inherits(l$geom, "GeomRect"), p$layers)[[1]]$data
  expect_true(all(veil$alpha > 0 & veil$alpha <= 0.85))
  expect_lt(max(veil$xmax), 1700)  # only the early years, with fade = 5
  # more fading with a higher threshold; none with 0 or NULL
  veil10 <- Filter(function(l) inherits(l$geom, "GeomRect"),
                   plot_milestone(by = "subject", type = "share", fade = 10)$layers)[[1]]$data
  expect_gt(max(veil10$xmax), max(veil$xmax))
  expect_false(has_veil(plot_milestone(by = "subject", type = "share", fade = 0)))
  expect_null(plot_milestone(by = "subject", type = "share", fade = NULL)$labels$caption)
  build(p)
})

test_that("plot_milestone(): several bandwidths, as line types", {
  p <- plot_milestone(by = "subject", bw_by = c("group", "common"))
  line <- Filter(function(l) inherits(l$geom, "GeomLine"), p$layers)[[1]]
  expect_equal(nlevels(line$data$method), 2)
  expect_match(levels(line$data$method)[1], "^SJ, per group: \\d+\u2013\\d+ years$")
  expect_match(levels(line$data$method)[2], "^SJ, common: \\d+ years$")
  build(p)
  build(plot_milestone(by = "aspect", type = "density", bw = c(10, 30)))
  p <- plot_milestone(bw = c("SJ", 15))
  line <- Filter(function(l) inherits(l$geom, "GeomLine"), p$layers)[[1]]
  expect_equal(levels(line$data$method)[2], "15 years")
  expect_error(plot_milestone(type = "dots", bw = c(10, 20)), "only with type")
  expect_error(plot_milestone(bw_by = "each"), "must be \"common\" or \"group\"")
})

test_that(".bw_specs(): every combination of bw and bw_by; numbers kept as numbers", {
  s <- milestoneR:::.bw_specs(c("SJ", 15), c("common", "group"))
  expect_equal(nrow(s), 4)
  expect_identical(s$bw[[2]], 15)
  expect_identical(s$bw[[1]], "SJ")
  expect_equal(s$bw_by, c("common", "common", "group", "group"))
})

test_that("plot_milestone(): errors", {
  expect_error(plot_milestone(type = "pie"), "should be one of")
  expect_error(plot_milestone(from = 2100), "no milestones")
})

# the names of the epochs: one text layer each
name_x <- function(l) vapply(l[[2]], function(z) z$data$x, numeric(1))
name_size <- function(l) vapply(l[[2]], function(z) z$aes_params$size, numeric(1))

test_that("geom_epochs(): inner boundaries inside xlim, names centred on what shows", {
  e <- define_epochs()
  l <- geom_epochs(e)
  expect_equal(l[[1]]$data$xintercept, epoch_boundaries(e)[-c(1, nrow(e) + 1)])
  expect_equal(name_x(l), e$midpoint)
  l <- geom_epochs(e, xlim = c(1750, 2010))
  expect_true(all(l[[1]]$data$xintercept > 1750))
  expect_equal(name_x(l)[1], (1750 + 1800) / 2)
  expect_null(geom_epochs(e, labels = FALSE)[[2]])
  expect_error(geom_epochs(data.frame(x = 1)), "data frame of epochs")
})

test_that(".wrap2() breaks at the space or hyphen nearest the middle", {
  w <- milestoneR:::.wrap2
  expect_equal(w("Early maps & diagrams"), "Early maps\n& diagrams")
  expect_equal(w("Re-birth"), "Re-\nbirth")
  expect_equal(w("Hi-Dim Vis"), "Hi-Dim\nVis")
  expect_equal(w("Golden Age"), "Golden\nAge")
  expect_equal(w("Prehistory"), "Prehistory")
})

test_that("plot_milestone(interactive = TRUE): tooltips, clicks, a details box", {
  skip_if_not_installed("ggiraph")
  skip_if_not_installed("htmltools")
  skip_if_not_installed("jsonlite")
  w <- plot_milestone(by = "aspect", type = "dots", interactive = TRUE)
  expect_s3_class(w, "shiny.tag.list")
  html <- as.character(htmltools::renderTags(w)$html)
  k <- as.integer(sub('.*id="ms-details-([0-9]+)".*', "\\1", html))
  expect_false(is.na(k))
  expect_match(html, "function showMilestone\\(mid, k\\)")
  # a second plot gets its own box
  w2 <- plot_milestone(by = "subject", type = "dots", interactive = TRUE)
  expect_match(as.character(htmltools::renderTags(w2)$html),
               paste0('id="ms-details-', k + 1, '"'))

  # the points: tooltip with date, tag and authors; onclick with the plot's number
  d <- milestoneR:::.add_interactivity(milestone_dates(by = list(A = c(80, 89))), box_id = 3)
  expect_match(d$tooltip[1], "<b>1786</b> &nbsp; Bar chart, line graph invented")
  expect_match(d$tooltip[1], "<i>William Playfair</i>")
  expect_equal(d$onclick, c("showMilestone(80, 3)", "showMilestone(89, 3)"))
  expect_true(all(is.na(milestoneR:::.add_interactivity(
    milestone_dates(by = list(A = 80)))$onclick)))

  # the details: one HTML entry per milestone
  det <- milestoneR:::.milestone_details(c(89, 80, 80))
  expect_named(det, c("80", "89"))
  expect_match(det[["80"]], '<div id="milestone-80">')

  expect_s3_class(plot_milestone(by = "aspect", type = "dots", interactive = TRUE,
                                 details = FALSE), "girafe")
  expect_error(plot_milestone(type = "lines", interactive = TRUE), "only with type")
})

test_that("geom_epochs(): names too wide for narrow epochs are drawn smaller", {
  e <- define_epochs()
  l <- geom_epochs(e, xlim = c(1500, 2010))
  sizes <- name_size(l)
  expect_equal(sizes[1:6], rep(3.2, 6))
  expect_true(all(sizes[7:8] < 3.2 & sizes[7:8] >= 2))
  # a wide panel: all at full size; a very narrow one: the minimum
  expect_equal(name_size(geom_epochs(e, panel_width = Inf)), rep(3.2, 8))
  expect_equal(name_size(geom_epochs(e, panel_width = 20, min_size = 1.5))[8], 1.5)
  fit <- milestoneR:::.fit_label_size(c("ab\nabcd", "x"), width = c(5, 100), size = 3,
                                      min_size = 1)
  expect_equal(fit, c(2, 3))  # (5 - 1) / (0.5 * 4) = 2; "x" fits at full size
})

test_that("plot_milestone(): panel_width is passed to geom_epochs()", {
  text_size <- function(p)
    unname(vapply(Filter(function(l) inherits(l$geom, "GeomText"), p$layers),
                  function(l) l$aes_params$size, numeric(1)))
  expect_true(any(text_size(plot_milestone()) < 3.2))
  expect_equal(text_size(plot_milestone(panel_width = Inf)), rep(3.2, 8))
  expect_equal(text_size(plot_milestone(panel_width = 220)),
               name_size(geom_epochs(xlim = c(1500, max(milestone_dates()$year)),
                                     panel_width = 220)))
})
