#' Lives of milestone authors
#'
#' `author_dates()` gives the years of birth and death of milestone authors, their
#' lifespans, the dates of their milestones, and a group they belong to (their country,
#' region, or the subject or aspect of their milestones). It is the data step for
#' `plot_author()`, as [milestone_dates()] is for [plot_milestone()].
#'
#' @details
#' **Years.** The years of birth and death come from the `lived` field of [authors()], e.g.
#' `"1759-1823"`, `"1945-"` (still living), `"c. 1930-2010"`, `"610BC-546BC"` or
#' `"190-120BC"` (both years BC). Years BC are negative. Vague values such as `"1700s"`, or a
#' single year, give `NA`. Where both exact dates are known (`birthdate`, `deathdate`), the
#' lifespan is computed from them; otherwise from the years.
#'
#' **Organizations.** Some "authors" are organizations, such as the American Statistical
#' Association or the U.S. Bureau of the Census, whose `lived` gives the years they were
#' founded (and dissolved). They are recognized as authors without given names whose name
#' contains a word such as "Association", "Society", "Institute", "Bureau" or "Office",
#' and are left out unless `organizations = TRUE`.
#'
#' **Groups** (`by`):
#' * `"country"`: the country of birth, the last part of `birthplace`. England, Scotland
#'   and Wales count as "UK". Countries with fewer than `min_n` authors are pooled as
#'   "Other".
#' * `"region"`: "Europe", "N. America" or "Other", from the country of birth.
#' * `"subject"` or `"aspect"`: the subject or aspect of the author's milestones; for an
#'   author with milestones of several, the most common (ties go to the first level).
#' * The name of another column of `x`, a vector with one value per author, or a named list
#'   of vectors of author ids (`aid`).
#'
#' Authors with no group (e.g. no birthplace, for `by = "country"`) are left out.
#'
#' @param x The authors: a data frame like [authors()] or a subset of it, or a vector of
#'   author ids (`aid`). The default is all authors.
#' @param by How to group the authors; see Details. `NULL` for one group, `"All"`.
#' @param organizations Keep authors that are organizations? See Details.
#' @param min_n For `by = "country"`: countries with fewer authors are pooled as "Other".
#'
#' @return A data frame with one row per author, and the columns
#'   \describe{
#'     \item{`aid`}{author id}
#'     \item{`name`}{"Family, Given", e.g. "Playfair, William"}
#'     \item{`birth`, `death`}{years of birth and death (negative for BC); `death` is `NA`
#'       for an author still living}
#'     \item{`lifespan`}{in years; `NA` unless both are known}
#'     \item{`living`}{`TRUE` for an author recorded as still living (`lived` like
#'       `"1945-"`)}
#'     \item{`organization`}{`TRUE` for an organization}
#'     \item{`milestones`}{a list: the dates of the author's milestones}
#'     \item{`first`}{the date of the author's first milestone}
#'     \item{`group`}{the group, a factor}
#'   }
#'   with the attribute `by`, a description of the grouping.
#'
#' @seealso [authors()], [milestone_dates()]
#' @family milestone plots
#' @export
#'
#' @examples
#' a <- author_dates()
#' head(a[, c("name", "birth", "death", "lifespan", "first")])
#' summary(a$lifespan)
#'
#' # age at first milestone
#' summary(a$first - a$birth)
#'
#' # by country of birth
#' table(author_dates(by = "country")$group)
author_dates <- function(x = authors(), by = NULL, organizations = FALSE, min_n = 5) {
  all_authors <- as.data.frame(authors())
  if (is.data.frame(x)) {
    if (!all(c("aid", "lname", "lived") %in% names(x)))
      stop("`x` must have the columns `aid`, `lname` and `lived`.", call. = FALSE)
    x <- as.data.frame(x)
  } else if (is.numeric(x)) {
    unknown <- setdiff(x, all_authors$aid)
    if (length(unknown))
      stop("Unknown author ids in `x`: ", paste(unknown, collapse = ", "), call. = FALSE)
    x <- all_authors[match(x, all_authors$aid), ]
  } else {
    stop("`x` must be a data frame of authors or a vector of author ids.", call. = FALSE)
  }
  # a grouping vector given for x must be subset along with it
  if (!is.null(by) && !is.list(by) && length(by) > 1 && length(by) != nrow(x))
    stop("`by` has length ", length(by), "; it should have one value for each of the ",
         nrow(x), " authors in `x`.", call. = FALSE)

  years <- .parse_lived(x$lived)
  given <- if ("givennames" %in% names(x)) x$givennames else rep(NA_character_, nrow(x))
  name <- ifelse(is.na(given) | given == "", x$lname, paste0(x$lname, ", ", given))
  org <- .is_organization(x$lname, given)

  lifespan <- years$death - years$birth
  if (all(c("birthdate", "deathdate") %in% names(x))) {
    exact <- as.numeric(as.Date(x$deathdate) - as.Date(x$birthdate)) / 365.25
    lifespan <- ifelse(is.na(exact), lifespan, exact)
  }

  # the dates of each author's milestones
  m2a <- as.data.frame(milestone2author())
  ms <- as.data.frame(milestone())
  m2a$year <- ms$date_from_numeric[match(m2a$mid, ms$mid)]
  m2a <- m2a[!is.na(m2a$year), ]
  mil <- lapply(x$aid, function(a) sort(m2a$year[m2a$aid == a]))
  first <- vapply(mil, function(y) if (length(y)) min(y) else NA_real_, numeric(1))

  d <- data.frame(aid = x$aid, name = name, birth = years$birth, death = years$death,
                  lifespan = lifespan, living = years$living & !org, organization = org)
  d$milestones <- mil
  d$first <- first

  grouping <- .author_groups(x, by, m2a, min_n)
  d$group <- grouping$group
  if (!organizations) d <- d[!d$organization, ]
  d <- d[!is.na(d$group), ]
  d$group <- droplevels(d$group)
  rownames(d) <- NULL
  attr(d, "by") <- grouping$label
  d
}

# Years of birth and death from `lived`: "1759-1823", "1945-", "c. 1930-2010",
# "1766-c.1810", "610BC-546BC", "190-120BC". Anything else gives NA.
.parse_lived <- function(lived) {
  s <- gsub("\\s+", "", ifelse(is.na(lived), "", lived))
  s <- gsub("c\\.", "", s)
  pat <- "^(\\d{1,4})(BC)?-(\\d{1,4})?(BC)?$"
  ok <- grepl(pat, s)
  b <- suppressWarnings(as.numeric(sub(pat, "\\1", s)))
  b_bc <- sub(pat, "\\2", s) == "BC"
  dth <- suppressWarnings(as.numeric(sub(pat, "\\3", s)))
  d_bc <- sub(pat, "\\4", s) == "BC"
  # "190-120BC": BC on the second year only, but the first is larger: both are BC
  b_bc <- b_bc | (d_bc & !is.na(dth) & b > dth)
  birth <- ifelse(ok, ifelse(b_bc, -b, b), NA_real_)
  death <- ifelse(ok, ifelse(d_bc, -dth, dth), NA_real_)
  living <- ok & grepl("-$", s)
  list(birth = birth, death = death, living = living)
}

.is_organization <- function(lname, given) {
  words <- paste0("Association|Society|Institute|Congress|Minist|Office|Bureau|Census|",
                  "Employees|Department|Company|Committee|Commission|Board|Agency|Survey")
  (is.na(given) | given == "") & grepl(words, lname)
}

# Country of birth, the last part of birthplace, with a few names made the same
.author_country <- function(birthplace) {
  ctry <- trimws(sub(".*,", "", birthplace))
  ctry[ctry %in% c("England", "Scotland", "Wales", "UK", "Great Britain")] <- "UK"
  ctry[grepl("Greece", ctry)] <- "Greece"
  ctry[ctry %in% c("Massachusetts", "United States")] <- "USA"
  ctry[ctry == ""] <- NA
  ctry
}

.author_groups <- function(x, by, m2a, min_n) {
  if (is.null(by)) {
    return(list(group = factor(rep("All", nrow(x))), label = "All authors"))
  }
  if (is.list(by) && !is.data.frame(by)) {
    if (is.null(names(by)) || any(names(by) == ""))
      stop("A list `by` must be named: one name for each group.", call. = FALSE)
    # an author in several groups: the first
    g <- rep(NA_character_, nrow(x))
    for (k in rev(names(by))) g[x$aid %in% by[[k]]] <- k
    return(list(group = factor(g, levels = names(by)), label = "Group"))
  }
  if (is.character(by) && length(by) == 1 && by %in% c("country", "region")) {
    ctry <- .author_country(x$birthplace)
    if (by == "country") {
      n <- table(ctry)
      big <- names(n)[n >= min_n]
      g <- ifelse(is.na(ctry), NA, ifelse(ctry %in% big, ctry, "Other"))
      levels <- c(names(sort(n[big], decreasing = TRUE)), if (any(g == "Other", na.rm = TRUE))
        "Other")
      return(list(group = factor(g, levels = levels), label = "Country"))
    }
    europe <- c("UK", "France", "Germany", "Italy", "Netherlands", "Belgium", "Denmark",
                "Ireland", "Spain", "Switzerland", "Austria", "Poland", "Russia", "Sweden",
                "Croatia", "Czech Republic", "Greece")
    g <- ifelse(is.na(ctry), NA, ifelse(ctry %in% europe, "Europe",
                ifelse(ctry %in% c("USA", "Canada"), "N. America", "Other")))
    return(list(group = factor(g, levels = c("Europe", "N. America", "Other")),
                label = "Region"))
  }
  if (is.character(by) && length(by) == 1 && by %in% c("subject", "aspect")) {
    link <- if (by == "subject") milestone2subject() else milestone2aspect()
    levels <- if (by == "subject") c("Physical", "Mathematical", "Human", "Other") else
      c("Cartography", "Statistics & Graphics", "Technology", "Other")
    link <- as.data.frame(link)
    link <- link[!duplicated(link[, c("mid", by)]), ]
    am <- merge(m2a[, c("aid", "mid")], link[, c("mid", by)], by = "mid")
    g <- vapply(x$aid, function(a) {
      v <- am[[by]][am$aid == a]
      if (!length(v)) return(NA_character_)
      tab <- table(factor(v, levels = levels))
      names(tab)[which.max(tab)]
    }, character(1))
    return(list(group = factor(g, levels = levels),
                label = c(subject = "Subject", aspect = "Aspect")[[by]]))
  }
  if (is.character(by) && length(by) == 1 && by %in% names(x)) {
    return(list(group = as.factor(x[[by]]), label = by))
  }
  if (is.character(by) && length(by) == 1 && nrow(x) != 1)
    stop("`by` = \"", by, "\" is not \"country\", \"region\", \"subject\", \"aspect\" ",
         "or a column of `x`.", call. = FALSE)
  if (length(by) != nrow(x))
    stop("`by` has length ", length(by), "; it should have one value for each of the ",
         nrow(x), " authors in `x`.", call. = FALSE)
  list(group = as.factor(by), label = "Group")
}
