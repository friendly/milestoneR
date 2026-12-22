#' Densities of milestone dates over time
#'
#' `milestone_density()` estimates how the milestones in each group are spread over time:
#' a kernel density of their dates, on a common grid of years, so that the groups can be
#' compared year by year. The density is also given as a rate (expected milestones per
#' year) and as each group's share of all milestones in that year.
#'
#' @details
#' **Bandwidth.** How smooth the densities are depends on the bandwidth, and comparisons
#' between groups depend on the choice of `bw_by`:
#' * `"common"` (the default) uses one bandwidth for all groups, chosen from all the dates
#'   together, so every group is shown in the same detail.
#' * `"group"` chooses a bandwidth for each group from its own dates. This can differ a
#'   lot: with the SJ rule, from about 10 years (subject Mathematical) to over 40 (aspect
#'   Technology), so that some groups look peaked and others flat partly because of the
#'   bandwidth.
#'
#' `bw` is either a number of years or the name of a rule: `"SJ"` (Sheather & Jones, the
#' default), `"nrd0"`, `"nrd"`, `"ucv"` or `"bcv"` (see [stats::bw.SJ()]). The bandwidth is
#' then multiplied by `adjust`.
#'
#' **Boundaries.** Near the ends of the range of years an ordinary kernel density falls
#' off, which would suggest fewer milestones at the start and at the end than there are.
#' The densities are corrected for this at `bounds` by reflection, with
#' [ggdist::density_bounded()].
#'
#' **Grid.** All groups are evaluated on the same grid of `n_grid` years, from the lower
#' to the upper bound, and are not trimmed to each group's own dates.
#'
#' @param d The dates, from [milestone_dates()].
#' @param bw The bandwidth, in years, or the name of a rule to choose it; see Details.
#' @param bw_by `"common"`: one bandwidth for all groups, chosen from all the dates
#'   together; `"group"`: a bandwidth for each group, from its own dates.
#' @param adjust A factor to multiply the bandwidth by, e.g. `adjust = 2` for a smoother
#'   density.
#' @param bounds The years at which the densities are corrected for the boundary: two
#'   numbers, either of which may be `NA` for no correction at that end. The default is
#'   the range of `d` (its `range` attribute: `from` and `to` in [milestone_dates()]).
#'   `bounds = NA` turns off the correction at both ends.
#' @param n_grid The number of years in the grid.
#'
#' @return A data frame with one row for each group and year of the grid, and the columns
#'   \describe{
#'     \item{`group`}{the group, a factor with the levels of `d$group`}
#'     \item{`year`}{the year}
#'     \item{`density`}{the density of the group's dates; it integrates to 1 over the grid}
#'     \item{`count`}{`density` times the number of milestones in the group: expected
#'       milestones per year}
#'     \item{`share`}{the group's share of `count` in that year, summed over groups; `NA`
#'       where there are none}
#'     \item{`n`}{the number of milestones in the group}
#'     \item{`bw`}{the bandwidth used, in years}
#'   }
#'   Groups with fewer than two dates are left out, with a warning. The bandwidths are also
#'   in the attribute `bw`, a named vector.
#'
#' @references Sheather, S. J. and Jones, M. C. (1991). A reliable data-based bandwidth
#'   selection method for kernel density estimation. *Journal of the Royal Statistical
#'   Society, Series B*, **53**, 683--690.
#' @seealso [milestone_dates()]; [ggdist::density_bounded()].
#' @family milestone plots
#' @export
#'
#' @examples
#' d <- milestone_dates(by = "subject")
#' dens <- milestone_density(d)
#' attr(dens, "bw")
#' head(dens)
#'
#' # Each subject's own bandwidth: these differ a lot
#' attr(milestone_density(d, bw_by = "group"), "bw")
#'
#' # Milestones per year, in base graphics
#' cols <- c("#0072B2", "#D55E00", "#009E73", "#999999")
#' plot(count ~ year, data = dens, type = "n", ylab = "Milestones per year")
#' for (i in seq_along(levels(dens$group))) {
#'   g <- dens[dens$group == levels(dens$group)[i], ]
#'   lines(g$year, g$count, col = cols[i], lwd = 2)
#' }
#' legend("topleft", legend = levels(dens$group), col = cols, lwd = 2, bty = "n")
milestone_density <- function(d, bw = "SJ", bw_by = c("common", "group"), adjust = 1,
                              bounds = NULL, n_grid = 512) {
  if (!is.data.frame(d) || !all(c("year", "group") %in% names(d)))
    stop("`d` must be a data frame with the columns `year` and `group`, ",
         "as from milestone_dates().", call. = FALSE)
  bw_by <- match.arg(bw_by)
  if (length(bw) != 1 || !(is.numeric(bw) || is.character(bw)) || is.na(bw))
    stop("`bw` must be one number or the name of a bandwidth rule.", call. = FALSE)
  if (!is.numeric(adjust) || length(adjust) != 1 || !(adjust > 0))
    stop("`adjust` must be a positive number.", call. = FALSE)
  d$group <- as.factor(d$group)

  # groups with fewer than two dates have no density
  n <- table(d$group)
  few <- names(n)[n < 2]
  if (length(few)) {
    warning("Left out, with fewer than two milestones: ", paste(few, collapse = ", "),
            call. = FALSE)
    d <- d[!d$group %in% few, ]
  }
  groups <- setdiff(levels(d$group), few)
  if (!length(groups)) stop("No group has two or more milestones.", call. = FALSE)

  if (is.null(bounds)) bounds <- attr(d, "range")
  if (is.null(bounds)) bounds <- range(d$year)
  if (length(bounds) == 1 && is.na(bounds)) bounds <- c(NA, NA)
  if (length(bounds) != 2)
    stop("`bounds` must be two years (either may be NA), or NA.", call. = FALSE)
  bounds <- unname(as.numeric(bounds))
  if (any(d$year < bounds[1], na.rm = TRUE) || any(d$year > bounds[2], na.rm = TRUE))
    stop("Some dates lie outside `bounds`.", call. = FALSE)

  # bandwidths, in years
  # common: from each milestone once, even if it is in more than one group
  all_years <- if ("mid" %in% names(d)) d$year[!duplicated(d$mid)] else d$year
  bws <- if (bw_by == "common") {
    stats::setNames(rep(.bandwidth(all_years, bw), length(groups)), groups)
  } else {
    vapply(groups, function(g) .bandwidth(d$year[d$group == g], bw), numeric(1))
  }
  bws <- bws * adjust

  # the grid: from bound to bound; an open end goes 3 bandwidths past the dates
  lo <- if (is.na(bounds[1])) min(d$year) - 3 * max(bws) else bounds[1]
  hi <- if (is.na(bounds[2])) max(d$year) + 3 * max(bws) else bounds[2]
  grid <- seq(lo, hi, length.out = n_grid)

  out <- do.call(rbind, lapply(groups, function(g) {
    y <- d$year[d$group == g]
    k <- ggdist::density_bounded(y, bandwidth = bws[[g]], bounds = bounds, trim = FALSE,
                                 n = n_grid)
    dens <- stats::approx(k$x, k$y, xout = grid, yleft = 0, yright = 0)$y
    data.frame(group = g, year = grid, density = dens, count = dens * length(y),
               n = length(y), bw = bws[[g]])
  }))
  out$group <- factor(out$group, levels = groups)
  total <- stats::ave(out$count, out$year, FUN = sum)
  out$share <- ifelse(total > 0, out$count / total, NA_real_)
  out <- out[, c("group", "year", "density", "count", "share", "n", "bw")]
  rownames(out) <- NULL
  attr(out, "bw") <- bws
  attr(out, "bounds") <- bounds
  out
}

# a bandwidth in years: a number, or a rule of stats::bw.*
.bandwidth <- function(x, bw) {
  if (is.numeric(bw)) {
    if (!(bw > 0)) stop("`bw` must be positive.", call. = FALSE)
    return(bw)
  }
  rules <- c(nrd0 = "bw.nrd0", nrd = "bw.nrd", ucv = "bw.ucv", bcv = "bw.bcv",
             sj = "bw.SJ", "sj-ste" = "bw.SJ")
  rule <- rules[tolower(bw)]
  if (is.na(rule))
    stop("Unknown bandwidth rule `bw` = \"", bw, "\"; use one of \"SJ\", \"nrd0\", ",
         "\"nrd\", \"ucv\", \"bcv\" or a number of years.", call. = FALSE)
  fun <- getExportedValue("stats", rule)
  if (identical(rule, "bw.SJ")) fun(x, method = "ste") else fun(x)
}
