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
#'   that milestones close in time can be told apart. With `interactive = TRUE` it can be
#'   explored with the mouse; see below.
#' * `"binned"`: one dot for each milestone, stacked in bins of `binwidth` years: exact
#'   counts, without smoothing or jitter (a dot plot, drawn with [ggdist::geom_dots()]).
#'   Stacks that would be too high for their row are squeezed to fit.
#' * `"raincloud"`: in each row, the density (the cloud) above the binned dots of the
#'   milestones (the rain).
#' * `"share"`: each group's share of the milestones over time, stacked to 100%. This shows
#'   the mix of groups in each period, but not how many milestones there were: a share of
#'   very few milestones looks as solid as a share of many. So the plot is faded where
#'   there are few milestones (see `fade`), and the rug shows where the milestones are.
#'
#' **Scaling** (types `"lines"`, `"density"` and `"raincloud"`): a density has area 1, so
#' it shows *when* a group's milestones happened, not *how many* there were.
#' * `"count"`: the density times the number of milestones in the group: milestones per
#'   year. Large groups look large, small groups may look flat.
#' * `"density"`: the density itself (area 1). Groups of different sizes look alike in size.
#' * `"max"`: each density divided by its own maximum, so each group fills its row and only
#'   the shape can be compared.
#'
#' **Bandwidth and boundaries**: see [milestone_density()]. By default one bandwidth is used
#' for all groups (`bw_by = "common"`), so that the groups are shown in the same detail.
#'
#' **Comparing bandwidths** (types `"lines"` and `"density"`): give `bw` or `bw_by` more
#' than one value, e.g. `bw_by = c("group", "common")` or `bw = c(10, 30)`, to draw the
#' densities for each, in different line types. With type `"density"` the first is filled
#' and the others are drawn as lines over it.
#'
#' **Interactive plot** (`type = "dots"`, `interactive = TRUE`): the plot is made into an
#' HTML widget with ggiraph, for the RStudio viewer, a browser, or an HTML document
#' (R Markdown, Quarto, a pkgdown site). Hovering over a dot shows the milestone's date,
#' tag line, authors and location, and fades the other dots; the plot can be zoomed. With
#' `details = TRUE`, clicking a dot shows the milestone's full entry (as from
#' [print_milestone()] with `result = "html"`) in a box under the plot. This needs the
#' packages ggiraph, htmltools and jsonlite.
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
#' @param type The kind of plot: `"lines"`, `"density"`, `"dots"`, `"binned"`,
#'   `"raincloud"` or `"share"`; see Details.
#' @param from,to The range of years; see [milestone_dates()].
#' @param bw,bw_by,adjust The bandwidth of the densities; see [milestone_density()]. `bw`
#'   and `bw_by` may have more than one value, to compare bandwidths; see Details.
#' @param scale How the densities are scaled: `"count"`, `"density"` or `"max"`; see
#'   Details. Not used for types `"dots"`, `"binned"` and `"share"`.
#' @param binwidth The width of the bins, in years, for types `"binned"` (default 5) and
#'   `"raincloud"` (default 3).
#' @param fade For `type = "share"`: fade the plot where there are fewer than this many
#'   milestones within one bandwidth either side of a year (the expected number, from the
#'   densities), as the shares there rest on only a few milestones. The fading grows as the
#'   number falls towards 0, and a caption says what it means. `0` or `NULL` for none.
#' @param epochs The epochs to mark, as from [define_epochs()]; `NULL` for none.
#' @param epoch_labels Show the names of the epochs along the top?
#' @param panel_width The width of the plot's panel, in mm, that the epoch names are
#'   fitted to: names too wide for their epoch are drawn smaller; see [geom_epochs()]. The
#'   default suits a figure about 7 inches wide; use e.g. 220 for 10 inches, or `Inf` to
#'   draw all names at full size.
#' @param rug Show the dates of the milestones as a rug (types `"lines"`, `"density"` and
#'   `"share"`)?
#' @param colors Colours for the groups: a vector, named by group or in the order of the
#'   groups. By default the Okabe-Ito colours, with a group `"Other"` in grey.
#' @param title The title of the plot. `NULL` gives a title from `by`, e.g. "Milestones by
#'   subject"; `NA` or `""` for none.
#' @param seed The random seed for the jitter of `type = "dots"`, so that the plot is the
#'   same each time. The random number generator of the session is not affected.
#'
#' @param interactive For `type = "dots"`: make an interactive plot? See Details.
#' @param details For an interactive plot: show the full entry of a milestone in a box
#'   under the plot when its dot is clicked?
#'
#' @return A ggplot object; for an interactive plot, a ggiraph widget, or with
#'   `details = TRUE`, the widget and the box for the details as an
#'   [htmltools::tagList()], which prints in the viewer and in an HTML document.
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
#' # Every milestone, by aspect: jittered, then stacked in 5-year bins
#' plot_milestone(by = "aspect", type = "dots")
#' plot_milestone(by = "aspect", type = "binned")
#'
#' # Density and dots together
#' plot_milestone(by = "subject", type = "raincloud")
#'
#' # The mix of subjects over time
#' plot_milestone(by = "subject", type = "share")
#'
#' # Each group's own bandwidth, against one for all
#' plot_milestone(by = "aspect", type = "density", bw_by = c("group", "common"),
#'                scale = "max")
#'
#' # Interactive: hover over a dot, click it for the full entry
#' if (interactive() && requireNamespace("ggiraph", quietly = TRUE)) {
#'   plot_milestone(by = "aspect", type = "dots", interactive = TRUE)
#' }
#'
#' # Europe and North America since 1700, without the epochs (with a warning that the only
#' # milestone from elsewhere is left out)
#' plot_milestone(by = "region", from = 1700, epochs = NULL)
#'
#' # Subject and aspect together, with patchwork
#' if (requireNamespace("patchwork", quietly = TRUE)) {
#'   library(patchwork)
#'   plot_milestone(by = "subject", type = "density") /
#'     plot_milestone(by = "aspect", type = "density")
#' }
plot_milestone <- function(x = milestone(), by = NULL,
                           type = c("lines", "density", "dots", "binned", "raincloud",
                                    "share"),
                           from = 1500, to = NULL,
                           bw = "SJ", bw_by = "common", adjust = 1,
                           scale = c("count", "density", "max"), binwidth = NULL,
                           fade = 5,
                           epochs = define_epochs(), epoch_labels = TRUE,
                           panel_width = 150, rug = TRUE,
                           colors = NULL, title = NULL, seed = 1,
                           interactive = FALSE, details = TRUE) {
  type <- match.arg(type)
  scale <- match.arg(scale)
  specs <- .bw_specs(bw, bw_by)
  if (nrow(specs) > 1 && !type %in% c("lines", "density"))
    stop("Several bandwidths can be compared only with type \"lines\" or \"density\".",
         call. = FALSE)
  if (is.null(binwidth)) binwidth <- if (type == "raincloud") 3 else 5
  if (interactive) {
    if (type != "dots")
      stop("`interactive = TRUE` works only with type \"dots\" for now.", call. = FALSE)
    .check_interactive()
  }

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

  box_id <- if (interactive && details) .next_widget_id()
  dens <- if (type %in% c("lines", "density", "raincloud", "share"))
    .densities(d, specs, adjust)

  p <- ggplot2::ggplot()
  if (!is.null(epochs))
    p <- p + geom_epochs(epochs, labels = epoch_labels, xlim = xlim,
                         panel_width = panel_width)

  p <- p + switch(type,
    lines     = .layers_lines(d, dens, cols, legend_labels, scale, rug),
    density   = .layers_density(d, dens, cols, scale, rug),
    dots      = .layers_dots(d, cols, seed, interactive, box_id),
    binned    = .layers_binned(d, cols, binwidth),
    raincloud = .layers_raincloud(d, dens, cols, scale, binwidth),
    share     = .layers_share(d, dens, cols, legend_labels, rug, fade))

  p <- p +
    ggplot2::scale_x_continuous("Year", limits = xlim, breaks = .year_breaks(xlim),
                                expand = ggplot2::expansion(0)) +
    ggplot2::labs(title = title) +
    .milestone_theme(epoch_labels = !is.null(epochs) && epoch_labels,
                     has_title = !is.null(title))
  several <- nlevels(dens$method) > 1
  if (type == "lines" && (length(groups) > 1 || several)) {
    p <- p + ggplot2::theme(
      legend.position = "inside", legend.position.inside = c(0.01, 0.99),
      legend.justification = c(0, 1),
      legend.background = ggplot2::element_rect(fill = ggplot2::alpha("white", 0.85),
                                                colour = NA))
  }
  if (type == "density" && several) {
    p <- p + ggplot2::theme(legend.position = "bottom")
  }
  if (type == "share") {
    p <- p + ggplot2::theme(legend.position = "bottom")
  }
  if (interactive) return(.girafe_milestone(p, d, box_id, length(groups)))
  p
}

# Is x already the result of milestone_dates()?
.is_dates <- function(x) {
  is.data.frame(x) && all(c("mid", "year", "group") %in% names(x)) &&
    !"date_from_numeric" %in% names(x)
}

# The bandwidths to draw: one row for each combination of bw and bw_by
.bw_specs <- function(bw, bw_by) {
  if (!length(bw) || !length(bw_by))
    stop("`bw` and `bw_by` must have at least one value.", call. = FALSE)
  bad <- setdiff(bw_by, c("common", "group"))
  if (length(bad))
    stop("`bw_by` must be \"common\" or \"group\", not \"", bad[1], "\".", call. = FALSE)
  bw <- as.list(bw)
  # c("SJ", 15) makes 15 a string: turn it back into a number
  bw <- lapply(bw, function(b) {
    num <- suppressWarnings(as.numeric(b))
    if (is.character(b) && !is.na(num)) num else b
  })
  specs <- expand.grid(i = seq_along(bw), bw_by = unique(bw_by),
                       stringsAsFactors = FALSE)
  specs$bw <- bw[specs$i]
  specs[, c("bw", "bw_by")]
}

# Densities for each bandwidth spec, with a factor `method` naming the spec
.densities <- function(d, specs, adjust) {
  out <- lapply(seq_len(nrow(specs)), function(i) {
    k <- milestone_density(d, bw = specs$bw[[i]], bw_by = specs$bw_by[i],
                           adjust = adjust)
    k$method <- .bw_label(specs$bw[[i]], specs$bw_by[i], attr(k, "bw"))
    k
  })
  labels <- vapply(out, function(k) k$method[1], character(1))
  dens <- do.call(rbind, out)
  dens$method <- factor(dens$method, levels = unique(labels))
  dens
}

# e.g. "SJ, common: 15 years", "SJ, per group: 10-34 years", "20 years"
.bw_label <- function(bw, bw_by, values) {
  r <- range(values)
  yrs <- if (diff(r) < 0.5) sprintf("%.0f years", r[1]) else
    sprintf("%.0f\u2013%.0f years", r[1], r[2])
  if (is.numeric(bw)) return(yrs)
  sprintf("%s, %s: %s", bw, if (bw_by == "common") "common" else "per group", yrs)
}

# "lines": the densities overlaid in one panel
.layers_lines <- function(d, dens, cols, legend_labels, scale, rug) {
  dens$y <- .scale_density(dens, scale)
  several <- nlevels(dens$method) > 1
  ylab <- c(count = "Milestones per year", density = "Density",
            max = "Density (scaled to its maximum)")[[scale]]
  list(
    if (rug) ggplot2::geom_rug(
      data = d, ggplot2::aes(x = .data$year, colour = .data$group), sides = "b",
      alpha = 0.6, length = ggplot2::unit(0.025, "npc"), inherit.aes = FALSE),
    ggplot2::geom_line(data = dens,
                       ggplot2::aes(x = .data$year, y = .data$y, colour = .data$group,
                                    linetype = .data$method,
                                    group = interaction(.data$group, .data$method)),
                       linewidth = 1),
    ggplot2::scale_colour_manual(NULL, values = cols, labels = legend_labels,
                                 drop = FALSE,
                                 guide = if (length(cols) > 1) "legend" else "none"),
    ggplot2::scale_linetype_manual("Bandwidth", values = .linetypes(dens$method),
                                   guide = if (several) "legend" else "none"),
    ggplot2::scale_y_continuous(ylab, expand = ggplot2::expansion(c(0, 0.05))),
    ggplot2::expand_limits(y = 0)
  )
}

# "density": one density per group, in rows (a ridgeline). With several bandwidths, the
# first is filled and the others are drawn as lines over it.
.layers_density <- function(d, dens, cols, scale, rug, height = 0.9) {
  rows <- .row_positions(d$group)
  dens <- .ridge_tops(dens, rows, scale, height)
  first <- dens[dens$method == levels(dens$method)[1], ]
  several <- nlevels(dens$method) > 1
  d$pos <- rows$pos[match(d$group, rows$group)]
  list(
    ggplot2::geom_ribbon(data = first,
                         ggplot2::aes(x = .data$year, ymin = .data$pos, ymax = .data$top,
                                      fill = .data$group, group = .data$group),
                         alpha = if (several) 0.3 else 0.55),
    ggplot2::geom_line(data = dens,
                       ggplot2::aes(x = .data$year, y = .data$top, colour = .data$group,
                                    linetype = .data$method,
                                    group = interaction(.data$group, .data$method)),
                       linewidth = if (several) 0.8 else 0.6),
    if (rug) ggplot2::geom_segment(
      data = d, ggplot2::aes(x = .data$year, xend = .data$year, y = .data$pos - 0.12,
                             yend = .data$pos - 0.02, colour = .data$group),
      alpha = 0.7, linewidth = 0.4),
    ggplot2::scale_fill_manual(values = cols, guide = "none"),
    ggplot2::scale_colour_manual(values = cols, guide = "none"),
    ggplot2::scale_linetype_manual("Bandwidth", values = .linetypes(dens$method),
                                   guide = if (several) "legend" else "none"),
    .row_scale(rows, c(min(rows$pos) - 0.2, max(rows$pos) + height))
  )
}

# the tops of the ridges: scaled densities, the largest `height` above its row
.ridge_tops <- function(dens, rows, scale, height) {
  h <- .scale_density(dens, scale)
  h <- h / max(h, na.rm = TRUE)
  dens$pos <- rows$pos[match(dens$group, rows$group)]
  dens$top <- dens$pos + height * h
  dens
}

# "dots": one jittered dot per milestone, in rows
.layers_dots <- function(d, cols, seed, interactive = FALSE, box_id = NULL,
                         jitter = 0.3) {
  rows <- .row_positions(d$group)
  d$pos <- rows$pos[match(d$group, rows$group)] +
    .with_seed(seed, stats::runif(nrow(d), -jitter, jitter))
  points <- if (interactive) {
    d <- .add_interactivity(d, box_id)
    ggiraph::geom_point_interactive(
      data = d,
      ggplot2::aes(x = .data$year, y = .data$pos, colour = .data$group,
                   tooltip = .data$tooltip, data_id = .data$mid,
                   onclick = .data$onclick),
      size = 2.8, alpha = 0.5)
  } else {
    ggplot2::geom_point(data = d,
                        ggplot2::aes(x = .data$year, y = .data$pos, colour = .data$group),
                        size = 2.8, alpha = 0.5)
  }
  list(
    points,
    ggplot2::scale_colour_manual(values = cols, guide = "none"),
    .row_scale(rows, c(min(rows$pos) - 0.5, max(rows$pos) + 0.5))
  )
}

# "binned": one dot per milestone, stacked in bins, in rows
.layers_binned <- function(d, cols, binwidth) {
  rows <- .row_positions(d$group)
  d$pos <- rows$pos[match(d$group, rows$group)]
  list(
    ggdist::geom_dots(data = d,
                      ggplot2::aes(x = .data$year, y = .data$pos, fill = .data$group,
                                   colour = .data$group, group = .data$group),
                      orientation = "horizontal", side = "top", scale = 0.9,
                      binwidth = binwidth, overflow = "compress", alpha = 0.8),
    ggplot2::scale_fill_manual(values = cols, guide = "none"),
    ggplot2::scale_colour_manual(values = cols, guide = "none"),
    .row_scale(rows, c(min(rows$pos) - 0.1, max(rows$pos) + 0.95))
  )
}

# "raincloud": the density above the row line, binned dots below it
.layers_raincloud <- function(d, dens, cols, scale, binwidth, height = 0.6) {
  rows <- .row_positions(d$group)
  dens <- .ridge_tops(dens, rows, scale, height)
  d$pos <- rows$pos[match(d$group, rows$group)]
  list(
    ggplot2::geom_ribbon(data = dens,
                         ggplot2::aes(x = .data$year, ymin = .data$pos, ymax = .data$top,
                                      fill = .data$group, group = .data$group),
                         alpha = 0.55),
    ggdist::geom_dots(data = d,
                      ggplot2::aes(x = .data$year, y = .data$pos, fill = .data$group,
                                   colour = .data$group, group = .data$group),
                      orientation = "horizontal", side = "bottom", scale = 0.35,
                      binwidth = binwidth, overflow = "compress", alpha = 0.9),
    ggplot2::scale_fill_manual(values = cols, guide = "none"),
    ggplot2::scale_colour_manual(values = cols, guide = "none"),
    .row_scale(rows, c(min(rows$pos) - 0.4, max(rows$pos) + height + 0.05))
  )
}

# "share": each group's share of the milestones, stacked to 100%
.layers_share <- function(d, dens, cols, legend_labels, rug, fade, max_alpha = 0.85) {
  dens$share[is.na(dens$share)] <- 0
  veil <- .share_fade(dens, fade, max_alpha)
  # the first group on top, as in the legend
  dens$group <- factor(dens$group, levels = rev(levels(dens$group)))
  list(
    ggplot2::geom_area(data = dens,
                       ggplot2::aes(x = .data$year, y = .data$share, fill = .data$group),
                       position = "stack", alpha = 0.75, colour = "white",
                       linewidth = 0.2),
    if (!is.null(veil)) ggplot2::geom_rect(
      data = veil, ggplot2::aes(xmin = .data$xmin, xmax = .data$xmax, ymin = 0, ymax = 1,
                                alpha = .data$alpha),
      fill = "white", colour = NA, inherit.aes = FALSE),
    if (!is.null(veil)) ggplot2::scale_alpha_identity(),
    if (!is.null(veil)) ggplot2::labs(caption = sprintf(
      "Faded where there are fewer than %s milestones within %.0f years either side.",
      format(fade), attr(veil, "bw"))),
    if (rug) ggplot2::geom_rug(
      data = d, ggplot2::aes(x = .data$year, colour = .data$group), sides = "b",
      alpha = 0.7, length = ggplot2::unit(0.025, "npc"), inherit.aes = FALSE),
    ggplot2::scale_fill_manual(NULL, values = cols, breaks = names(cols),
                               labels = legend_labels),
    ggplot2::scale_colour_manual(values = cols, guide = "none"),
    ggplot2::scale_y_continuous("Share of milestones",
                                labels = function(x) paste0(round(100 * x), "%"),
                                expand = ggplot2::expansion(0))
  )
}

# For the share plot: white strips over the years where the expected number of milestones
# within one bandwidth either side, m = (total milestones per year) * 2 * bw, is below
# `fade`; more opaque as m falls to 0. NULL when nothing is faded.
.share_fade <- function(dens, fade, max_alpha) {
  if (is.null(fade) || !(fade > 0)) return(NULL)
  bw <- mean(unique(dens$bw))  # with bw_by = "group", the mean of the bandwidths
  years <- sort(unique(dens$year))
  total <- as.vector(tapply(dens$count, dens$year, sum))
  m <- total * 2 * bw
  alpha <- max_alpha * (1 - pmin(1, m / fade))
  step <- diff(years[1:2])
  veil <- data.frame(xmin = years - step / 2, xmax = years + step / 2, alpha = alpha)
  veil$xmin[1] <- years[1]
  veil$xmax[length(years)] <- years[length(years)]
  veil <- veil[veil$alpha > 0, ]
  if (!nrow(veil)) return(NULL)
  attr(veil, "bw") <- bw
  veil
}

# line types for the bandwidth specs: solid, then dashed, dotted, ...
.linetypes <- function(method) {
  types <- c("solid", "22", "12", "42", "1242")
  stats::setNames(rep_len(types, nlevels(method)), levels(method))
}

# the density, scaled for display: count, density, or each to its own maximum
.scale_density <- function(dens, scale) {
  key <- if ("method" %in% names(dens)) interaction(dens$group, dens$method) else dens$group
  switch(scale,
         count   = dens$count,
         density = dens$density,
         max     = dens$density / stats::ave(dens$density, key, FUN = max))
}

# one row per group, the first group at the top; labels with n
.row_positions <- function(group) {
  groups <- levels(group)
  n <- table(group)
  data.frame(group = groups, pos = rev(seq_along(groups)),
             label = sprintf("%s\n(n = %d)", groups, as.vector(n[groups])))
}

.row_scale <- function(rows, limits) {
  # oob: keep values outside the limits (ggdist's dot geoms extend a whole row past y)
  ggplot2::scale_y_continuous(NULL, breaks = rows$pos, labels = rows$label,
                              limits = limits, expand = ggplot2::expansion(0),
                              oob = function(x, range) x)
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
#' broken into two lines, at the space or hyphen nearest the middle; the names of epochs
#' that are still too narrow for them (such as the 25-year epochs after 1950) are drawn
#' smaller (see `panel_width`).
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
#' @param panel_width The width of the plot's panel, in mm, that the names are fitted to.
#'   A name too wide for its epoch at this width is drawn smaller, down to `min_size`. The
#'   default, 150 mm, suits a figure about 7 inches wide; use a smaller value for a
#'   narrower figure, or `Inf` to draw all names at `size`.
#' @param min_size The smallest size for the names of narrow epochs.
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
                        size = 3.2, label_colour = "grey30", panel_width = 150,
                        min_size = 2) {
  .geom_epochs(epochs, labels, xlim, colour, linetype, linewidth, size, label_colour,
               panel_width, min_size)
}

# `panel`: for a faceted plot, a list of the facet variables (e.g. list(group = "Europe"))
# of the one panel to draw the names in; NULL draws them in every panel
.geom_epochs <- function(epochs = define_epochs(), labels = TRUE, xlim = NULL,
                         colour = "grey60", linetype = "dashed", linewidth = 0.3,
                         size = 3.2, label_colour = "grey30", panel_width = 150,
                         min_size = 2, panel = NULL) {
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
  labs <- vapply(epochs$label[show], .wrap2, character(1), USE.NAMES = FALSE)
  sizes <- .fit_label_size(labs, (end - start)[show] / diff(xlim) * panel_width,
                           size, min_size)
  list(
    if (length(inner))
      ggplot2::geom_vline(xintercept = inner, colour = colour, linetype = linetype,
                          linewidth = linewidth),
    # one layer per name, as each has its own size (not mapped, so no size scale is used)
    if (labels && any(show))
      lapply(seq_along(labs), function(k) {
        lab <- data.frame(x = ((start + end) / 2)[show][k], y = Inf, label = labs[k])
        if (!is.null(panel)) lab <- cbind(lab, as.data.frame(panel))
        ggplot2::geom_text(data = lab, ggplot2::aes(x = .data$x, y = .data$y,
                                                    label = .data$label),
                           inherit.aes = FALSE, vjust = -0.25, size = sizes[k],
                           lineheight = 0.9, colour = label_colour)
      }),
    ggplot2::coord_cartesian(clip = "off")
  )
}

# The size for each label so that its longest line fits in `width` mm: a character is
# about 0.5 times the text size wide, plus 1 mm of space; never above size or below
# min_size.
.fit_label_size <- function(labels, width, size, min_size) {
  chars <- vapply(strsplit(labels, "\n", fixed = TRUE), function(l) max(nchar(l)),
                  numeric(1))
  fit <- (width - 1) / (0.5 * chars)
  pmax(min_size, pmin(size, fit))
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
