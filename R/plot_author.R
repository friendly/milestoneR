#' Plot the lives of milestone authors
#'
#' `plot_author()` shows when the authors of milestones lived, how long they lived, and how
#' old they were when they made their milestones, for all authors or compared across groups
#' (country or region of birth, subject or aspect of their milestones, or a grouping of
#' your own). It goes with [plot_milestone()]: the same epochs, colours and axis of years.
#'
#' @details
#' The types:
#' * `"lifespans"`: a line for each author from birth to death, as in Joseph Priestley's
#'   *Chart of Biography* (1765), with the author's name at its left and the author's
#'   milestones as dots on it. Authors still living have a line to the present, ending in
#'   an arrow. With `pack = TRUE` (the default) lives that don't overlap share a row, as in
#'   Priestley's chart, so that many authors fit; with `pack = FALSE` each author has a row,
#'   in order of birth. With groups, each group has a panel.
#' * `"distribution"`: the distribution of the authors' ages at death, for each group: the
#'   density, a dot for each author, and the median with the middle 50% and 95%. Authors
#'   still living are left out.
#' * `"age"`: each milestone at its date (x) and its author's age then (y), with a smooth
#'   curve (loess) of age over time. A milestone published after its author died (e.g.
#'   Bayes' essay, 1763) is drawn as an open circle.
#'
#' Only authors whose years of birth and death are known (or who are still living), and
#' whose lives overlap the range of years `from`, `to`, can be shown; the others are counted
#' in a message. Organizations are left out; see [author_dates()].
#'
#' The height of the figure is yours to choose: for all authors with `type = "lifespans"`,
#' about 9 to 12 inches.
#'
#' @param x The authors: a data frame like [authors()] or a subset of it, a vector of
#'   author ids, or the result of [author_dates()] (in which case `by` is not used).
#' @param by How to group the authors; see [author_dates()]: `"country"`, `"region"`,
#'   `"subject"`, `"aspect"`, a column, a vector or a named list. `NULL` for all together.
#' @param type The kind of plot: `"lifespans"`, `"distribution"` or `"age"`; see Details.
#' @param from,to The range of years. `to = NULL` is the current year.
#' @param pack For `type = "lifespans"`: put lives that don't overlap (with their names) in
#'   the same row?
#' @param labels For `type = "lifespans"`: show the authors' names?
#' @param label_size The size of the names, in mm.
#' @param milestones For `type = "lifespans"`: show the authors' milestones as dots?
#' @param epochs,epoch_labels,panel_width The epochs to mark, and their names; see
#'   [plot_milestone()] and [geom_epochs()]. Not used for `type = "distribution"`.
#'   `panel_width` is also used to fit the names in packed rows.
#' @param colors Colours for the groups; see [plot_milestone()].
#' @param title The title. `NULL` gives one from `type` and `by`; `NA` or `""` for none.
#'
#' @return A ggplot object.
#' @seealso [author_dates()], [plot_milestone()]
#' @family milestone plots
#' @export
#'
#' @examples
#' # All authors since 1500 need a tall figure, about 10 by 11 inches:
#' # plot_author()
#'
#' # Authors of milestones on human subjects (population, economics, health, ...)
#' human <- author_dates(by = "subject")
#' human <- human[human$group == "Human", ]
#' plot_author(human, from = 1700,
#'             title = "Lives of authors of milestones on human subjects")
#'
#' # A few authors, one row each
#' au <- authors()
#' some <- au$aid[au$lname %in% c("Priestley", "Playfair", "Minard", "Nightingale",
#'                                "Galton", "Tukey", "Tufte")]
#' plot_author(some, pack = FALSE, from = 1700, label_size = 3)
#'
#' # How long did they live? How old were they at their milestones?
#' plot_author(by = "region", type = "distribution")
#' plot_author(type = "age")
plot_author <- function(x = authors(), by = NULL,
                        type = c("lifespans", "distribution", "age"),
                        from = 1500, to = NULL,
                        pack = TRUE, labels = TRUE, label_size = 2.2, milestones = TRUE,
                        epochs = define_epochs(), epoch_labels = TRUE, panel_width = 150,
                        colors = NULL, title = NULL) {
  type <- match.arg(type)
  if (is.null(to)) to <- as.numeric(format(Sys.Date(), "%Y"))
  if (!is.numeric(from) || !is.numeric(to) || length(from) != 1 || length(to) != 1 ||
      from >= to)
    stop("`from` and `to` must be years, with `from` before `to`.", call. = FALSE)
  xlim <- c(from, to)

  n_nogroup <- 0
  if (.is_author_dates(x)) {
    d <- x
  } else {
    d <- author_dates(x, by = by)
    if (!is.null(by)) n_nogroup <- nrow(author_dates(x)) - nrow(d)
  }
  d <- d[!d$organization, ]
  known <- !is.na(d$birth) & (!is.na(d$death) | d$living)
  end <- ifelse(d$living, to, d$death)
  shown <- known & end >= from & d$birth <= to
  if (type == "distribution") shown <- shown & !d$living
  n_out <- sum(!shown)
  if (n_out) {
    why <- if (type == "distribution") "unknown years, still living, or outside"
           else "unknown years, or outside"
    message(n_out, " author", if (n_out > 1) "s" else "", " not shown (", why, " ",
            from, "-", to, ").")
  }
  if (n_nogroup)
    message(n_nogroup, " author", if (n_nogroup > 1) "s" else "", " with no ",
            tolower(attr(d, "by")), " not shown.")
  d <- d[shown, ]
  if (!nrow(d)) stop("There are no authors to plot.", call. = FALSE)
  d$group <- droplevels(as.factor(d$group))
  groups <- levels(d$group)
  cols <- .group_colours(groups, colors)

  if (is.null(title)) {
    by_label <- attr(d, "by")
    what <- switch(type, lifespans = "Lives of milestone authors",
                   distribution = "Age at death of milestone authors",
                   age = "Age of authors at their milestones")
    title <- if (is.null(by_label) || identical(by_label, "All authors")) what
             else paste(what, "by", tolower(by_label))
  }
  if (length(title) != 1 || is.na(title) || identical(title, "")) title <- NULL

  if (type == "distribution") return(.author_distribution(d, cols, title))

  has_epochs <- !is.null(epochs)
  p <- ggplot2::ggplot()
  faceted <- type == "lifespans" && length(groups) > 1
  if (has_epochs)
    p <- p + .geom_epochs(epochs, labels = epoch_labels, xlim = xlim,
                          panel_width = panel_width,
                          panel = if (faceted)
                            list(group = factor(groups[1], levels = groups)))
  p <- p + switch(type,
    lifespans = .layers_lifespans(d, cols, xlim, pack, labels, label_size, milestones,
                                  panel_width),
    age       = .layers_age(d, cols, xlim))
  p <- p +
    ggplot2::scale_x_continuous("Year", limits = xlim, breaks = .year_breaks(xlim),
                                expand = ggplot2::expansion(0)) +
    ggplot2::labs(title = title) +
    .milestone_theme(epoch_labels = has_epochs && epoch_labels,
                     has_title = !is.null(title))
  if (type == "lifespans") {
    p <- p + ggplot2::theme(axis.text.y = ggplot2::element_blank(),
                            plot.margin = ggplot2::margin(
                              t = if (is.null(title) && has_epochs && epoch_labels) 30
                                  else 6, r = 12, b = 6, l = 14),
                            panel.grid.major.y = ggplot2::element_blank(),
                            strip.text.y = ggplot2::element_text(angle = 0, hjust = 0,
                                                                 face = "bold"))
    if (faceted)
      p <- p + ggplot2::facet_grid(group ~ ., scales = "free_y", space = "free_y",
                                   labeller = ggplot2::as_labeller(.n_labels(d$group)))
  }
  if (type == "age" && length(groups) > 1)
    p <- p + ggplot2::theme(legend.position = "bottom")
  p
}

# Is x already the result of author_dates()?
.is_author_dates <- function(x) {
  is.data.frame(x) && all(c("aid", "birth", "death", "living", "organization",
                            "milestones", "group") %in% names(x))
}

# "Group (n = 12)", named by group
.n_labels <- function(group) {
  n <- table(group)
  stats::setNames(sprintf("%s (n = %d)", names(n), as.vector(n)), names(n))
}

# "Playfair, William" -> "Playfair, W."; "Charles Joseph" -> "C. J."
.short_name <- function(name) {
  family <- sub(",.*", "", name)
  given <- ifelse(grepl(",", name), trimws(sub("^[^,]*,", "", name)), "")
  initials <- vapply(strsplit(given, "[ ]+"), function(g) {
    g <- g[g != ""]
    if (!length(g)) return("")
    paste(ifelse(grepl("^[A-Z]\\.?$", g), sub("\\.?$", ".", g),
                 ifelse(grepl("^[a-z]", g), g, paste0(substr(g, 1, 1), "."))),
          collapse = " ")
  }, character(1))
  ifelse(initials == "", family, paste0(family, ", ", initials))
}

# Rows for the lifespans: one per author, or packed (first fit, in order of birth)
# (unpacked: in order of `birth`, the start of the line, whatever the room for the name)
.lifespan_rows <- function(left, right, group, pack, gap, birth = left) {
  row <- integer(length(left))
  for (g in unique(group)) {
    i <- which(group == g)
    if (!pack) {
      i <- i[order(birth[i], right[i])]
      row[i] <- rev(seq_along(i))     # first born at the top
      next
    }
    i <- i[order(left[i], right[i])]
    ends <- numeric(0)
    for (k in i) {
      free <- which(ends + gap <= left[k])
      r <- if (length(free)) free[1] else length(ends) + 1
      ends[r] <- right[k]
      row[k] <- r
    }
    row[i] <- max(row[i]) + 1 - row[i]  # row 1 (earliest) at the top
  }
  row
}

.layers_lifespans <- function(d, cols, xlim, pack, labels, label_size, milestones,
                              panel_width) {
  start <- pmax(d$birth, xlim[1])
  end <- pmin(ifelse(d$living, xlim[2], d$death), xlim[2])
  d$label <- .short_name(d$name)
  # the names, in years: about 0.5 * size mm a character, and 1 mm to spare
  per_mm <- diff(xlim) / panel_width
  width <- if (labels) (0.5 * label_size * nchar(d$label) + 1) * per_mm else 0
  # a name goes left of its line, or right of it if there is no room on the left
  left_side <- start - width >= xlim[1]
  lo <- ifelse(left_side, start - width, start)
  hi <- ifelse(left_side, end, end + width)
  d$row <- .lifespan_rows(lo, hi, d$group, pack, gap = 1.5 * per_mm, birth = start)
  seg <- data.frame(group = d$group, row = d$row, start = start, end = end,
                    living = d$living, label = d$label, left_side = left_side)

  layers <- list(
    ggplot2::geom_segment(data = seg[!seg$living, ],
                          ggplot2::aes(x = .data$start, xend = .data$end,
                                       y = .data$row, yend = .data$row,
                                       colour = .data$group),
                          linewidth = 0.8, lineend = "butt"),
    ggplot2::geom_segment(data = seg[seg$living, ],
                          ggplot2::aes(x = .data$start, xend = .data$end,
                                       y = .data$row, yend = .data$row,
                                       colour = .data$group),
                          linewidth = 0.8, lineend = "butt",
                          arrow = ggplot2::arrow(length = ggplot2::unit(1.6, "mm"),
                                                 type = "closed")),
    ggplot2::scale_colour_manual(values = cols, guide = "none"),
    ggplot2::scale_y_continuous(NULL, expand = ggplot2::expansion(add = 0.8))
  )
  if (milestones) {
    pts <- do.call(rbind, lapply(seq_len(nrow(d)), function(i) {
      y <- d$milestones[[i]]
      y <- y[y >= xlim[1] & y <= xlim[2]]
      if (length(y)) data.frame(group = d$group[i], row = d$row[i], year = y)
    }))
    if (!is.null(pts))
      layers <- c(layers, list(
        ggplot2::geom_point(data = pts, ggplot2::aes(x = .data$year, y = .data$row),
                            shape = 21, size = 1.3, stroke = 0.4, colour = "black",
                            fill = "white")))
  }
  if (labels) {
    layers <- c(layers, list(
      ggplot2::geom_text(data = seg[seg$left_side, ],
                         ggplot2::aes(x = .data$start, y = .data$row, label = .data$label),
                         hjust = 1, nudge_x = -0.5 * diff(xlim) / panel_width,
                         size = label_size, colour = "grey15"),
      ggplot2::geom_text(data = seg[!seg$left_side, ],
                         ggplot2::aes(x = .data$end, y = .data$row, label = .data$label),
                         hjust = 0, nudge_x = 1.5 * diff(xlim) / panel_width,
                         size = label_size, colour = "grey15")))
  }
  layers
}

# one row per milestone of each author: the year, and the author's age then
.author_ages <- function(d, xlim) {
  out <- do.call(rbind, lapply(seq_len(nrow(d)), function(i) {
    y <- d$milestones[[i]]
    y <- y[y >= xlim[1] & y <= xlim[2]]
    if (length(y))
      data.frame(aid = d$aid[i], name = d$name[i], group = d$group[i], year = y,
                 age = y - d$birth[i],
                 after_death = !is.na(d$death[i]) & y > d$death[i])
  }))
  if (is.null(out)) stop("None of these authors has a milestone to plot.", call. = FALSE)
  out
}

.layers_age <- function(d, cols, xlim) {
  a <- .author_ages(d, xlim)
  a$group <- factor(a$group, levels = levels(d$group))
  # n = authors (with a milestone in the range), not milestones
  labels <- .n_labels(a$group[!duplicated(a$aid)])
  layers <- list(
    ggplot2::geom_point(data = a[!a$after_death, ],
                        ggplot2::aes(x = .data$year, y = .data$age, colour = .data$group),
                        size = 1.8, alpha = 0.8),
    ggplot2::geom_point(data = a[a$after_death, ],
                        ggplot2::aes(x = .data$year, y = .data$age, colour = .data$group),
                        size = 1.8, shape = 1, stroke = 0.8),
    ggplot2::scale_colour_manual(NULL, values = cols, labels = labels),
    ggplot2::scale_y_continuous("Age at milestone (years)",
                                limits = c(0, NA), expand = ggplot2::expansion(c(0, 0.05)))
  )
  if (nrow(a) >= 10)
    layers <- c(list(ggplot2::geom_smooth(data = a, ggplot2::aes(x = .data$year,
                                                                 y = .data$age),
                                          method = "loess", formula = y ~ x,
                                          colour = "grey30", fill = "grey80",
                                          linewidth = 0.7)), layers)
  if (any(a$after_death))
    layers <- c(layers, list(ggplot2::labs(
      caption = "Open circles: published after the author's death")))
  layers
}

.author_distribution <- function(d, cols, title) {
  d <- d[!is.na(d$lifespan), ]
  d$group <- factor(d$group, levels = rev(levels(d$group)))   # first group at the top
  labels <- .n_labels(d$group)
  ggplot2::ggplot(d, ggplot2::aes(x = .data$lifespan, y = .data$group)) +
    ggdist::stat_slab(ggplot2::aes(fill = .data$group), alpha = 0.45,
                      scale = 0.6, normalize = "groups") +
    ggdist::stat_dots(ggplot2::aes(fill = .data$group, colour = .data$group),
                      side = "bottom", scale = 0.4, binwidth = 1, overflow = "compress",
                      position = ggplot2::position_nudge(y = -0.04)) +
    ggdist::stat_pointinterval(.width = c(0.5, 0.95), point_size = 1.8,
                               colour = "black") +
    ggplot2::scale_fill_manual(values = cols, guide = "none") +
    ggplot2::scale_colour_manual(values = cols, guide = "none") +
    ggplot2::scale_y_discrete(NULL, labels = labels) +
    ggplot2::scale_x_continuous("Age at death (years)",
                                breaks = seq(0, 110, by = 10)) +
    ggplot2::labs(title = title) +
    ggplot2::theme_minimal(base_size = 12) +
    ggplot2::theme(panel.grid.minor = ggplot2::element_blank(),
                   panel.grid.major.y = ggplot2::element_blank(),
                   axis.text.y = ggplot2::element_text(colour = "grey10"),
                   plot.title = ggplot2::element_text(face = "bold"))
}
