#' The `milestones` class: print, summarize and plot a set of milestones
#'
#' [milestone()], and [search_milestones()], [search_keywords()] and [search_authors()]
#' with `output = "data"`, return a data frame of milestones with the class `milestones`
#' (on top of the tibble it is stored as). The class keeps its columns, and stays when the
#' rows are subset with `[` or [subset()]; it gives these methods:
#'
#' * `print()`: a short listing, one line per milestone (its id, date and tag line), and
#'   the number of milestones and their range of dates. Use [print_milestone()] for the
#'   full entries, or `as.data.frame()` to see the table itself.
#' * `summary()`: the number of milestones, their range of dates, and the counts by epoch,
#'   subject, aspect and region.
#' * `plot()`: a plot of the milestones over time, by [plot_milestone()].
#'
#' If the columns these methods need are not there (after selecting columns), `print()`
#' prints the data frame as usual; `summary()` and `plot()` need `date_from_numeric`.
#'
#' @param x,object A data frame of milestones, of class `milestones`.
#' @param n The number of milestones to list; `Inf` for all.
#' @param width The width of the listing, in characters; longer tag lines are cut.
#' @param ... For `plot()`: arguments to [plot_milestone()], e.g. `by` and `type`. Not used
#'   by `print()` and `summary()`.
#'
#' @return `print()` returns `x` invisibly. `summary()` returns an object of class
#'   `summary.milestones`: a list with `n` (the number of milestones), `range` (their
#'   first and last dates), and `counts`, a list of tables of the counts by `epoch`,
#'   `subject`, `aspect` and `region`. `plot()` returns a ggplot object.
#'
#' @seealso [milestone()], [print_milestone()], [plot_milestone()]
#' @name milestones
#' @export
#'
#' @examples
#' ms <- milestone()
#' ms
#' print(ms, n = 3)
#'
#' # a subset keeps the class
#' maps <- search_keywords("map", output = "data")
#' class(maps)
#' maps
#' summary(maps)
#' plot(maps, by = "subject", type = "binned")
print.milestones <- function(x, n = 10, width = getOption("width"), ...) {
  if (!all(c("mid", "date_from_numeric", "tag") %in% names(x))) {
    print(.strip_milestones(x), ...)
    return(invisible(x))
  }
  cat(.milestones_header(x), "\n", sep = "")
  if (nrow(x)) {
    show <- utils::head(x, n)
    mid <- formatC(show$mid, width = max(3, nchar(max(show$mid))))
    date <- formatC(.format_year(show$date_from_numeric), width = -7, flag = "-")
    lines <- paste0(mid, "  ", date, "  ", show$tag)
    cat(cli::ansi_strtrim(lines, width), sep = "\n")
    more <- if (nrow(x) > nrow(show)) sprintf("... and %d more. ", nrow(x) - nrow(show))
    cat("# ", more, "Full entries: print_milestone(); the table: as.data.frame().\n",
        sep = "")
  }
  invisible(x)
}

#' @rdname milestones
#' @export
summary.milestones <- function(object, ...) {
  if (!"date_from_numeric" %in% names(object))
    stop("A summary needs the column `date_from_numeric`.", call. = FALSE)
  years <- object$date_from_numeric
  epochs <- define_epochs(extend = TRUE)
  epoch <- factor(get_epoch(years, epochs), levels = epochs$label)
  counts <- list(epoch = table(epoch, dnn = NULL))
  if ("mid" %in% names(object)) {
    counts$subject <- table(milestone_dates(object, by = "subject", from = -Inf)$group,
                            dnn = NULL)
    counts$aspect <- table(milestone_dates(object, by = "aspect", from = -Inf)$group,
                           dnn = NULL)
  }
  if ("location" %in% names(object)) {
    region <- addNA(milestone_region(object), ifany = TRUE)
    levels(region)[is.na(levels(region))] <- "(no location)"
    counts$region <- table(region, dnn = NULL)
  }
  structure(list(n = nrow(object),
                 range = if (any(!is.na(years))) range(years, na.rm = TRUE) else c(NA, NA),
                 counts = counts),
            class = "summary.milestones")
}

#' @rdname milestones
#' @export
print.summary.milestones <- function(x, ...) {
  cat(.milestones_header(n = x$n, range = x$range), "\n", sep = "")
  titles <- c(epoch = "By epoch", subject = "By subject", aspect = "By aspect",
              region = "By region")
  for (k in names(x$counts)) {
    tab <- x$counts[[k]]
    cat("\n", titles[[k]], ":\n", sep = "")
    cat(sprintf("  %-*s %4d", max(nchar(names(tab))), names(tab), as.vector(tab)),
        sep = "\n")
  }
  invisible(x)
}

#' @rdname milestones
#' @export
plot.milestones <- function(x, ...) {
  plot_milestone(x, ...)
}

# Give a data frame of milestones the class "milestones" (once)
.as_milestones <- function(x) {
  if (!inherits(x, "milestones")) class(x) <- c("milestones", class(x))
  x
}

.strip_milestones <- function(x) {
  class(x) <- setdiff(class(x), "milestones")
  x
}

# "296 milestones, 11710 BC to 2009"
.milestones_header <- function(x = NULL, n = nrow(x), range = NULL) {
  if (is.null(range) && !is.null(x)) {
    yrs <- x$date_from_numeric
    range <- if (any(!is.na(yrs))) range(yrs, na.rm = TRUE) else c(NA, NA)
  }
  what <- sprintf("# %d milestone%s", n, if (n == 1) "" else "s")
  if (n && !anyNA(range)) {
    what <- if (range[1] == range[2]) paste0(what, ", ", .format_year(range[1])) else
      paste0(what, ", ", .format_year(range[1]), " to ", .format_year(range[2]))
  }
  what
}

# years as text: 1786, 6200 BC
.format_year <- function(y) {
  out <- ifelse(y < 0, paste(as.character(-y), "BC"), as.character(y))
  out[is.na(y)] <- "?"
  out
}
