#' Plot milestones over time
#'
#' `plot_milestone()` shows how milestones are spread over time, for all milestones or
#' compared across groups (subject, aspect, region, or a grouping of your own), in one of
#' several forms. The forms share the data, the epochs, the colours and the axis of years,
#' so that changing `type` shows the same data in another way.
#'
#' @details
#' The types:
#' * `"lines"`: the densities of the groups, overlaid in one panel. With `scale = "count"`
#'   (the default) the curves are expected milestones per year, so the groups can be
#'   compared directly at any year. With `by = NULL` this is the density of all milestones.
#' * `"density"`: one density for each group, in its own row (a ridgeline plot), with a rug
#'   of the milestones' dates under it.
#' * `"dots"`: one dot for each milestone, in a row for each group, jittered vertically so
#'   that milestones close in time can be told apart.
#'
#' **Scaling** (types `"lines"` and `"density"`): a density has area 1, so it shows *when* a
#' group's milestones happened, not *how many* there were.
#' * `"count"`: the density times the number of milestones in the group: milestones per
#'   year. Large groups look large, small groups may look flat.
#' * `"density"`: the density itself (area 1). Groups of different sizes look alike in size.
#' * `"max"`: each density divided by its own maximum, so each group fills its row and only
#'   the shape can be compared.
#'
#' **Bandwidth and boundaries**: see [milestone_density()]. By default one bandwidth is used
#' for all groups (`bw_by = "common"`), so that the groups are shown in the same detail.
#'
#' The result is a ggplot object, so it can be changed by adding layers, scales or themes
#' with `+`. The epoch names are drawn above the panel, outside the plot region
#' (`coord_cartesian(clip = "off")`); with a title, the title is moved up to make room for
#' them.
#'
#' @param x The milestones: a data frame of milestones, like [milestone()] or a subset of
#'   it, a vector of milestone ids, or the result of [milestone_dates()] (in which case
#'   `by`, `from` and `to` are not used).
#' @param by How to group the milestones; see [milestone_dates()]. `NULL` for all
#'   milestones together.
#' @param type The kind of plot: `"lines"`, `"density"` or `"dots"`; see Details.
#' @param from,to The range of years; see [milestone_dates()].
#' @param bw,bw_by,adjust The bandwidth of the densities; see [milestone_density()].
#' @param scale How the densities are scaled: `"count"`, `"density"` or `"max"`; see
#'   Details. Not used for `type = "dots"`.
#' @param epochs The epochs to mark, as from [define_epochs()]; `NULL` for none.
#' @param epoch_labels Show the names of the epochs along the top?
#' @param rug Show the dates of the milestones as a rug (types `"lines"` and `"density"`)?
#' @param colors Colours for the groups: a vector, named by group or in the order of the
#'   groups. By default the Okabe-Ito colours, with a group `"Other"` in grey.
#' @param title The title of the plot. `NULL` gives a title from `by`, e.g. "Milestones by
#'   subject"; `NA` or `""` for none.
#' @param seed The random seed for the jitter of `type = "dots"`, so that the plot is the
#'   same each time. The random number generator of the session is not affected.
#'
#' @return A ggplot object.
#'
#' @seealso [milestone_dates()], [milestone_density()], [geom_epochs()]
#' @family milestone plots
#' @importFrom ggplot2 .data
#' @export
#'
#' @examples
#' # All milestones from 1500 on
#' plot_milestone()
#'
#' # Compare subjects: milestones per year
#' plot_milestone(by = "subject")
#'
#' # The same, one row for each subject; then each scaled to its own maximum
#' plot_milestone(by = "subject", type = "density")
#' plot_milestone(by = "subject", type = "density", scale = "max")
#'
#' # Every milestone, by aspect
#' plot_milestone(by = "aspect", type = "dots")
#'
#' # Each group's own bandwidth, instead of one for all
#' plot_milestone(by = "aspect", bw_by = "group")
#'
#' # Europe and North America since 1700, without the epochs
#' plot_milestone(by = "region", from = 1700, epochs = NULL)
#'
#' # Subject and aspect together, with patchwork
#' if (requireNamespace("patchwork", quietly = TRUE)) {
#'   library(patchwork)
#'   plot_milestone(by = "subject", type = "density") /
#'     plot_milestone(by = "aspect", type = "density")
#' }
plot_milestone <- function(x = milestone(), by = NULL,
                           type = c("lines", "density", "dots"),
                           from = 1500, to = NULL,
                           bw = "SJ", bw_by = c("common", "group"), adjust = 1,
                           scale = c("count", "density", "max"),
                           epochs = define_epochs(), epoch_labels = TRUE, rug = TRUE,
                           colors = NULL, title = NULL, seed = 1) {
  type <- match.arg(type)
  bw_by <- match.arg(bw_by)
  scale <- match.arg(scale)

  if (.is_dates(x)) {
    d <- x
  } else {
    d <- milestone_dates(x, by = by, from = from, to = to)
  }
  if (!nrow(d)) stop("There are no milestones to plot.", call. = FALSE)
  d$group <- droplevels(as.factor(d$group))
  xlim <- attr(d, "range")
  if (is.null(xlim) || anyNA(xlim)) xlim <- range(d$year)
  xlim <- unname(xlim)

  groups <- levels(d$group)
  n <- table(d$group)
  cols <- .group_colours(groups, colors)
  legend_labels <- sprintf("%s (n = %d)", groups, as.vector(n))
  if (is.null(title)) {
    by_label <- attr(d, "by")
    title <- if (is.null(by_label) || identical(by_label, "All milestones"))
      "Milestones over time" else paste("Milestones by", tolower(by_label))
  }
  if (length(title) != 1 || is.na(title) || identical(title, "")) title <- NULL

  p <- ggplot2::ggplot()
  if (!is.null(epochs))
    p <- p + geom_epochs(epochs, labels = epoch_labels, xlim = xlim)

  p <- p + switch(type,
    lines   = .layers_lines(d, cols, legend_labels, bw, bw_by, adjust, scale, rug),
    density = .layers_density(d, cols, bw, bw_by, adjust, scale, rug),
    dots    = .layers_dots(d, cols, seed))

  p <- p +
    ggplot2::scale_x_continuous("Year", limits = xlim, breaks = .year_breaks(xlim),
                                expand = ggplot2::expansion(0)) +
    ggplot2::labs(title = title) +
    .milestone_theme(epoch_labels = !is.null(epochs) && epoch_labels,
                     has_title = !is.null(title))
  if (type == "lines" && length(groups) > 1) {
    p <- p + ggplot2::theme(
      legend.position = "inside", legend.position.inside = c(0.01, 0.99),
      legend.justification = c(0, 1),
      legend.background = ggplot2::element_rect(fill = ggplot2::alpha("white", 0.85),
                                                colour = NA))
  }
  p
}

# Is x already the result of milestone_dates()?
.is_dates <- function(x) {
  is.data.frame(x) && all(c("mid", "year", "group") %in% names(x)) &&
    !"date_from_numeric" %in% names(x)
}

# "lines": the densities overlaid in one panel
.layers_lines <- function(d, cols, legend_labels, bw, bw_by, adjust, scale, rug) {
  dens <- milestone_density(d, bw = bw, bw_by = bw_by, adjust = adjust)
  dens$y <- .scale_density(dens, scale)
  ylab <- c(count = "Milestones per year", density = "Density",
            max = "Density (scaled to its maximum)")[[scale]]
  list(
    if (rug) ggplot2::geom_rug(
      data = d, ggplot2::aes(x = .data$year, colour = .data$group), sides = "b",
      alpha = 0.6, length = ggplot2::unit(0.025, "npc"), inherit.aes = FALSE),
    ggplot2::geom_line(data = dens,
                       ggplot2::aes(x = .data$year, y = .data$y, colour = .data$group),
                       linewidth = 1),
    ggplot2::scale_colour_manual(NULL, values = cols, labels = legend_labels,
                                 drop = FALSE),
    ggplot2::scale_y_continuous(ylab, expand = ggplot2::expansion(c(0, 0.05))),
    ggplot2::expand_limits(y = 0)
  )
}

# "density": one density per group, in rows (a ridgeline)
.layers_density <- function(d, cols, bw, bw_by, adjust, scale, rug, height = 0.9) {
  dens <- milestone_density(d, bw = bw, bw_by = bw_by, adjust = adjust)
  h <- .scale_density(dens, scale)
  h <- h / max(h, na.rm = TRUE)
  rows <- .row_positions(d$group)
  dens$pos <- rows$pos[match(dens$group, rows$group)]
  dens$top <- dens$pos + height * h
  d$pos <- rows$pos[match(d$group, rows$group)]
  list(
    ggplot2::geom_ribbon(data = dens,
                         ggplot2::aes(x = .data$year, ymin = .data$pos, ymax = .data$top,
                                      fill = .data$group, group = .data$group),
                         alpha = 0.55),
    ggplot2::geom_line(data = dens,
                       ggplot2::aes(x = .data$year, y = .data$top, colour = .data$group,
                                    group = .data$group),
                       linewidth = 0.6),
    if (rug) ggplot2::geom_segment(
      data = d, ggplot2::aes(x = .data$year, xend = .data$year, y = .data$pos - 0.12,
                             yend = .data$pos - 0.02, colour = .data$group),
      alpha = 0.7, linewidth = 0.4),
    ggplot2::scale_fill_manual(values = cols, guide = "none"),
    ggplot2::scale_colour_manual(values = cols, guide = "none"),
    .row_scale(rows, c(min(rows$pos) - 0.2, max(rows$pos) + height))
  )
}

# "dots": one jittered dot per milestone, in rows
.layers_dots <- function(d, cols, seed, jitter = 0.3) {
  rows <- .row_positions(d$group)
  d$pos <- rows$pos[match(d$group, rows$group)] +
    .with_seed(seed, stats::runif(nrow(d), -jitter, jitter))
  list(
    ggplot2::geom_point(data = d,
                        ggplot2::aes(x = .data$year, y = .data$pos, colour = .data$group),
                        size = 2.8, alpha = 0.5),
    ggplot2::scale_colour_manual(values = cols, guide = "none"),
    .row_scale(rows, c(min(rows$pos) - 0.5, max(rows$pos) + 0.5))
  )
}

# the density, scaled for display: count, density, or each group to its own maximum
.scale_density <- function(dens, scale) {
  switch(scale,
         count   = dens$count,
         density = dens$density,
         max     = dens$density / stats::ave(dens$density, dens$group, FUN = max))
}

# one row per group, the first group at the top; labels with n
.row_positions <- function(group) {
  groups <- levels(group)
  n <- table(group)
  data.frame(group = groups, pos = rev(seq_along(groups)),
             label = sprintf("%s\n(n = %d)", groups, as.vector(n[groups])))
}

.row_scale <- function(rows, limits) {
  ggplot2::scale_y_continuous(NULL, breaks = rows$pos, labels = rows$label,
                              limits = limits, expand = ggplot2::expansion(0))
}

# Okabe-Ito colours, in order, with "Other" (or a single group) as given below
.group_colours <- function(groups, colors = NULL) {
  if (!is.null(colors)) {
    if (!is.null(names(colors))) {
      missing <- setdiff(groups, names(colors))
      if (length(missing))
        stop("No colour for group(s): ", paste(missing, collapse = ", "), call. = FALSE)
      return(colors[groups])
    }
    if (length(colors) < length(groups))
      stop("`colors` has ", length(colors), " colours for ", length(groups), " groups.",
           call. = FALSE)
    return(stats::setNames(colors[seq_along(groups)], groups))
  }
  # Okabe-Ito: blue, vermillion, bluish green, orange, sky blue, reddish purple, yellow
  okabe <- c("#0072B2", "#D55E00", "#009E73", "#E69F00", "#56B4E9", "#CC79A7", "#F0E442")
  cols <- character(length(groups))
  other <- groups == "Other"
  if (sum(!other) > length(okabe))
    stop("There are ", sum(!other), " groups; give `colors` for more than ",
         length(okabe), ".", call. = FALSE)
  cols[!other] <- okabe[seq_len(sum(!other))]
  cols[other] <- "#999999"
  stats::setNames(cols, groups)
}

# breaks every 50 years for a long range, else pretty ones
.year_breaks <- function(xlim) {
  if (diff(xlim) >= 200) {
    seq(ceiling(xlim[1] / 50) * 50, xlim[2], by = 50)
  } else {
    b <- pretty(xlim, n = 8)
    b[b >= xlim[1] & b <= xlim[2]]
  }
}

.milestone_theme <- function(epoch_labels = TRUE, has_title = TRUE) {
  room <- if (epoch_labels) 30 else 6
  ggplot2::theme_minimal(base_size = 12) +
    ggplot2::theme(
      panel.grid.minor = ggplot2::element_blank(),
      panel.grid.major.x = ggplot2::element_blank(),
      axis.text.y = ggplot2::element_text(colour = "grey10", lineheight = 0.95),
      legend.position = "none",
      plot.title = ggplot2::element_text(face = "bold",
                                         margin = ggplot2::margin(b = room)),
      plot.margin = ggplot2::margin(t = if (has_title) 6 else room, r = 12, b = 6, l = 6))
}

# evaluate expr with a given random seed, leaving the session's RNG state as it was
.with_seed <- function(seed, expr) {
  if (is.null(seed)) return(expr)
  old <- if (exists(".Random.seed", envir = globalenv(), inherits = FALSE))
    get(".Random.seed", envir = globalenv(), inherits = FALSE)
  on.exit({
    if (is.null(old)) rm(".Random.seed", envir = globalenv())
    else assign(".Random.seed", old, envir = globalenv())
  })
  set.seed(seed)
  expr
}


#' Epochs in a plot of years
#'
#' `geom_epochs()` marks the epochs of the history of data visualization in a ggplot whose
#' x axis is years: dashed lines at the boundaries between epochs, and the names of the
#' epochs along the top. [plot_milestone()] uses it, and it can be added to any ggplot of
#' years with `+`.
#'
#' The names are drawn above the panel, so the plot needs room at the top: a title with a
#' bottom margin, or a top plot margin, of about 30 points (see the example). They are
#' broken into two lines, at the space or hyphen nearest the middle, to fit narrow epochs.
#' To draw them outside the panel, `geom_epochs()` adds `coord_cartesian(clip = "off")`,
#' which replaces another Cartesian coordinate system in the plot.
#'
#' @param epochs The epochs, as from [define_epochs()].
#' @param labels Show the names of the epochs?
#' @param xlim The range of years in the plot, if it is smaller than the range of the
#'   epochs: only the boundaries inside it are drawn, and the names are centred on the
#'   part of each epoch inside it. `NULL` for the range of the epochs.
#' @param colour,linetype,linewidth The look of the boundary lines.
#' @param size,label_colour The size (in mm, as for [ggplot2::geom_text()]) and colour of
#'   the names.
#'
#' @return A list of ggplot components, to add to a plot with `+`.
#' @seealso [define_epochs()], [plot_milestone()]
#' @family milestone plots
#' @export
#'
#' @examples
#' library(ggplot2)
#' d <- milestone_dates()
#' ggplot(d, aes(x = year)) +
#'   geom_epochs(xlim = c(1500, 2010)) +
#'   geom_histogram(binwidth = 10, boundary = 1500, fill = "grey60") +
#'   scale_x_continuous(limits = c(1500, 2010), expand = expansion(0)) +
#'   theme_minimal() +
#'   theme(plot.margin = margin(t = 30, r = 10, b = 5, l = 5))
geom_epochs <- function(epochs = define_epochs(), labels = TRUE, xlim = NULL,
                        colour = "grey60", linetype = "dashed", linewidth = 0.3,
                        size = 3.2, label_colour = "grey30") {
  if (!is.data.frame(epochs) || !all(c("start", "end", "label") %in% names(epochs)))
    stop("`epochs` must be a data frame of epochs, as from define_epochs().",
         call. = FALSE)
  if (is.null(xlim)) xlim <- range(c(epochs$start, epochs$end))
  # finite ends of extended epochs (-Inf, current year) are cut to xlim
  start <- pmax(epochs$start, xlim[1])
  end <- pmin(epochs$end, xlim[2])
  bounds <- epoch_boundaries(epochs)
  inner <- bounds[bounds > xlim[1] & bounds < xlim[2]]
  show <- end > start
  list(
    if (length(inner))
      ggplot2::geom_vline(xintercept = inner, colour = colour, linetype = linetype,
                          linewidth = linewidth),
    if (labels && any(show))
      ggplot2::annotate("text", x = ((start + end) / 2)[show], y = Inf,
                        label = vapply(epochs$label[show], .wrap2, character(1)),
                        vjust = -0.25, size = size, lineheight = 0.9,
                        colour = label_colour),
    ggplot2::coord_cartesian(clip = "off")
  )
}

# break a label into two lines at the space or hyphen nearest the middle
.wrap2 <- function(label) {
  chars <- strsplit(label, "")[[1]]
  at <- which(chars %in% c(" ", "-"))
  at <- at[at > 1 & at < length(chars)]
  if (!length(at)) return(label)
  splits <- lapply(at, function(i) {
    if (chars[i] == " ")
      c(substr(label, 1, i - 1), substr(label, i + 1, nchar(label)))
    else
      c(substr(label, 1, i), substr(label, i + 1, nchar(label)))
  })
  best <- which.min(vapply(splits, function(s) max(nchar(s)), numeric(1)))
  paste(splits[[best]], collapse = "\n")
}
