#' Dates of milestones, by group
#'
#' `milestone_dates()` gives the date of each milestone, with the group it belongs to:
#' its subject, its aspect, its region, or a grouping of your own. It is the data step
#' for plots of milestones over time, and for [milestone_density()].
#'
#' The date of a milestone is its start date, `date_from_numeric` in [milestone()].
#' Milestones without a date, without a group (for example a milestone that has no
#' aspect), or outside the range `from`..`to` are left out.
#'
#' A milestone may belong to more than one group (when `by` is a list of milestone ids
#' that overlap, or if a milestone has two subjects); it then has one row for each group.
#'
#' @param x The milestones: a data frame of milestones, like [milestone()] or a subset of
#'   it (it needs the columns `mid` and `date_from_numeric`), or a vector of milestone
#'   ids (`mid`). The default is all milestones.
#' @param by How to group the milestones:
#'   * `NULL`: one group, `"All"`.
#'   * `"subject"` or `"aspect"`: the milestone's subject or aspect, from
#'     [milestone2subject()] or [milestone2aspect()]. The levels are in a fixed order, with
#'     `"Other"` last.
#'   * `"region"`: where the milestone was developed, from [milestone_region()].
#'   * The name of another column of `x`.
#'   * A vector or factor, one value for each row of `x`.
#'   * A named list of vectors of milestone ids, one for each group, e.g.
#'     `list(Playfair = c(...), Minard = c(...))`.
#' @param from,to The range of years to keep. `from` defaults to 1500, before which there
#'   are few milestones; use `-Inf` for all. `to = NULL` keeps all later milestones.
#'
#' @return A data frame with one row for each milestone in each of its groups, and the
#'   columns
#'   \describe{
#'     \item{`mid`}{milestone id}
#'     \item{`year`}{the date of the milestone, as a number}
#'     \item{`group`}{the group, a factor}
#'   }
#'   It has two attributes: `by`, a description of the grouping (used for titles and
#'   legends), and `range`, the years `from` and `to` (with `to = NULL` replaced by the
#'   last year in the data). [milestone_density()] uses `range` for the boundaries of the
#'   densities.
#'
#' @seealso [milestone_density()] for densities of these dates; [milestone_region()];
#'   [define_epochs()] for the epochs of the history of data visualization.
#' @family milestone plots
#' @export
#'
#' @examples
#' d <- milestone_dates(by = "subject")
#' head(d)
#' table(d$group)
#'
#' # by region, and by a grouping of your own
#' table(milestone_dates(by = "region")$group)
#'
#' ms <- milestone()
#' maps <- search_keywords("map")
#' others <- setdiff(ms$mid, maps)
#' d <- milestone_dates(by = list(Maps = maps, Others = others))
#' tapply(d$year, d$group, median)
milestone_dates <- function(x = milestone(), by = NULL, from = 1500, to = NULL) {
  ms <- milestone()
  if (is.data.frame(x)) {
    if (!all(c("mid", "date_from_numeric") %in% names(x)))
      stop("`x` must have the columns `mid` and `date_from_numeric`.", call. = FALSE)
  } else if (is.numeric(x)) {
    unknown <- setdiff(x, ms$mid)
    if (length(unknown))
      stop("Unknown milestone ids in `x`: ", paste(unknown, collapse = ", "), call. = FALSE)
    x <- ms[match(x, ms$mid), ]
  } else {
    stop("`x` must be a data frame of milestones or a vector of milestone ids.",
         call. = FALSE)
  }
  x <- as.data.frame(x)

  if (is.null(by)) {
    d <- data.frame(mid = x$mid, group = factor(rep("All", nrow(x))))
    label <- "All milestones"
  } else if (is.list(by) && !is.data.frame(by)) {
    if (is.null(names(by)) || any(names(by) == ""))
      stop("A list `by` must be named: one name for each group.", call. = FALSE)
    d <- data.frame(mid = unlist(by, use.names = FALSE),
                    group = factor(rep(names(by), lengths(by)), levels = names(by)))
    d <- d[d$mid %in% x$mid, ]
    label <- "Group"
  } else if (is.character(by) && length(by) == 1 &&
             by %in% c("subject", "aspect", "region")) {
    d <- switch(by,
      subject = .class_link(milestone2subject(), "subject",
                            c("Physical", "Mathematical", "Human", "Other")),
      aspect  = .class_link(milestone2aspect(), "aspect",
                            c("Cartography", "Statistics & Graphics", "Technology", "Other")),
      region  = data.frame(mid = x$mid, group = milestone_region(x)))
    d <- d[d$mid %in% x$mid, ]
    label <- c(subject = "Subject", aspect = "Aspect", region = "Region")[[by]]
  } else if (is.character(by) && length(by) == 1 && by %in% names(x)) {
    d <- data.frame(mid = x$mid, group = as.factor(x[[by]]))
    label <- by
  } else {
    if (is.character(by) && length(by) == 1 && nrow(x) != 1)
      stop("`by` = \"", by, "\" is not \"subject\", \"aspect\", \"region\" or a column ",
           "of `x`.", call. = FALSE)
    if (length(by) != nrow(x))
      stop("`by` has length ", length(by), "; it should have one value for each of the ",
           nrow(x), " milestones in `x`.", call. = FALSE)
    d <- data.frame(mid = x$mid, group = as.factor(by))
    label <- "Group"
  }

  d <- d[!is.na(d$group), ]
  d$year <- x$date_from_numeric[match(d$mid, x$mid)]
  if (is.null(from)) from <- -Inf
  keep <- !is.na(d$year) & d$year >= from
  if (!is.null(to)) keep <- keep & d$year <= to
  d <- d[keep, c("mid", "year", "group")]
  d <- d[order(d$group, d$year, d$mid), ]
  rownames(d) <- NULL
  if (is.null(to)) to <- if (nrow(d)) max(d$year) else NA_real_
  if (is.infinite(from)) from <- if (nrow(d)) min(d$year) else NA_real_
  attr(d, "by") <- label
  attr(d, "range") <- c(from = from, to = to)
  d
}

# one row per milestone and class, from a link table; duplicate links dropped
.class_link <- function(link, var, levels) {
  link <- as.data.frame(link)
  link <- link[!duplicated(link[, c("mid", var)]), ]
  data.frame(mid = link$mid, group = factor(link[[var]], levels = levels))
}


#' Region of milestones
#'
#' `milestone_region()` classifies milestones by where they were developed, from their
#' `location`: Europe, North America, or elsewhere. This is the classification used in
#' `vignette("visualizing-milestones")` to compare Europe and North America
#' (cf. Friendly, 2005, Fig. 6).
#'
#' The country is taken as the last part of the `location`, after the last comma.
#' Locations in the UK and the rest of Europe (including Russia) count as `"Europe"`, those
#' in the USA and Canada as `"N. America"`. Other locations (e.g. China, Egypt, Israel,
#' Libya and Turkey) are `"Other"`; milestones without a location are `NA`.
#'
#' @param x A data frame of milestones, like [milestone()] or a subset of it, with the
#'   column `location`.
#'
#' @return A factor with levels `"Europe"`, `"N. America"` and `"Other"`, one value for
#'   each row of `x`.
#'
#' @references Friendly, M. (2005). Milestones in the history of data visualization: A
#'   case study in statistical historiography. In C. Weihs and W. Gaul (eds.),
#'   *Classification: The Ubiquitous Challenge*, 34--52. Springer.
#' @family milestone plots
#' @export
#'
#' @examples
#' ms <- milestone()
#' table(milestone_region(ms), useNA = "ifany")
milestone_region <- function(x = milestone()) {
  if (!"location" %in% names(x))
    stop("`x` must have the column `location`.", call. = FALSE)
  europe <- c("UK", "England", "Scotland", "Ireland", "London", "France", "Germany",
              "Italy", "Netherlands", "Belgium", "Austria", "Switzerland", "Spain",
              "Russia", "Denmark", "Sweden", "Hungary", "Greece", "Rhone Valley", "Europe")
  n_america <- c("USA", "Canada", "Iowa", "American Statistical Association",
                 "North America")
  country <- trimws(sub(".*,", "", gsub("[()]", "", x$location)))
  region <- ifelse(country %in% europe, "Europe",
                   ifelse(country %in% n_america, "N. America", "Other"))
  region[is.na(x$location) | trimws(x$location) == ""] <- NA
  factor(region, levels = c("Europe", "N. America", "Other"))
}
