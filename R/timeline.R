#' Milestones as data for an interactive timeline
#'
#' `milestone_timeline_data()` collects, for each milestone, what an interactive timeline
#' needs: its start and end years, short title, aspect and subject, authors, place, a
#' plain-text description, a thumbnail image and a link to its page on the Milestones website.
#' `export_milestones_timeline()` writes the same data as a JSON file (or a JavaScript file
#' that defines it), to be read by a timeline viewer. `view_timeline()` opens the prototype
#' viewer that comes with the package in a web browser.
#'
#' The viewer is a single HTML page that uses the D3 JavaScript library. It replaces the
#' SIMILE Timeline used on the Milestones website, with a detail band and an overview band
#' (drag across the overview to zoom); a choice of time scale (linear, epochs of equal width,
#' or log of the years before 2030); filters by aspect; a search box; and a panel with the
#' details of the milestone that was clicked.
#'
#' @param base_url The URL of the Milestones website, used for the links to each milestone's
#'   page and for the image thumbnails.
#' @param file Path of the file to write. If it ends in `.js`, the data are written as
#'   JavaScript, `window.MILESTONES = [...]`, which a page opened from a local file can read;
#'   otherwise as JSON.
#' @param dir Directory in which to put the viewer and its data. The default is a new
#'   temporary directory.
#' @param browse If `TRUE`, open the viewer in a web browser.
#' @param ... Passed to `milestone_timeline_data()`.
#'
#' @return `milestone_timeline_data()` returns a data frame with one row per milestone and
#'   columns `mid`, `start`, `end`, `date` (as text), `title`, `aspect`, `subject`, `authors`,
#'   `location`, `description`, `image`, `thumb` and `url`.
#'   `export_milestones_timeline()` returns that data frame, invisibly.
#'   `view_timeline()` returns the path of the viewer's HTML file, invisibly.
#' @export
#' @examples
#' tl <- milestone_timeline_data()
#' head(tl[, c("start", "title", "aspect")])
#'
#' \dontrun{
#' view_timeline()
#' }
milestone_timeline_data <- function(base_url = "https://www.datavis.ca/milestones/") {
  ms <- milestone()
  ms <- ms[order(ms$date_from_numeric, ms$mid), ]
  first_of <- function(link, value) {
    link <- link[!duplicated(link$mid), ]
    link[[value]][match(ms$mid, link$mid)]
  }

  # Authors, joined by "; "
  m2a <- milestone2author()
  aut <- authors()
  i <- match(m2a$aid, aut$aid)
  m2a$name <- trimws(paste(ifelse(is.na(aut$givennames[i]), "", aut$givennames[i]),
                           ifelse(is.na(aut$lname[i]), "", aut$lname[i])))
  m2a <- m2a[!is.na(m2a$name) & !m2a$name %in% c("", "NA", "Unknown"), ]
  aut_by_mid <- tapply(m2a$name, m2a$mid, paste, collapse = "; ")

  # The first image of each milestone, and its thumbnail (in _thumbs/, prefixed tn_)
  med <- mediaitem()
  img <- med[med$type == "image" & !is.na(med$url), ]
  img <- img[!duplicated(img$mid), ]
  image <- img$url[match(ms$mid, img$mid)]
  image <- sub("^http://(www\\.)?datavis\\.ca/milestones/", base_url, image)
  thumb <- ifelse(is.na(image), NA_character_,
                  paste0(dirname(image), "/_thumbs/tn_", basename(image)))

  # Link to the milestone's page: index.php?group=<menu group>&mid=ms<mid>
  group <- as.character(cut(ms$date_from_numeric,
                            breaks = c(-Inf, 1600, 1700, 1800, 1850, 1900, 1950, 1975, Inf),
                            labels = c("Pre-1600", "1600s", "1700s", "1800+", "1850+",
                                       "1900+", "1950+", "1975+"),
                            right = FALSE))
  url <- paste0(base_url, "index.php?group=", utils::URLencode(group, reserved = TRUE),
                "&mid=ms", ms$mid)

  start <- ms$date_from_numeric
  end <- ifelse(is.na(ms$date_to_numeric), start, pmax(start, ms$date_to_numeric))

  data.frame(
    mid         = ms$mid,
    start       = start,
    end         = end,
    date        = timeline_date_text(start, end),
    title       = ms$tag,
    aspect      = ifelse(is.na(asp <- first_of(milestone2aspect(), "aspect")), "Other", asp),
    subject     = first_of(milestone2subject(), "subject"),
    authors     = unname(aut_by_mid[as.character(ms$mid)]),
    location    = ms$location,
    description = ms$description,
    image       = image,
    thumb       = thumb,
    url         = url,
    stringsAsFactors = FALSE
  )
}

#' @rdname milestone_timeline_data
#' @export
export_milestones_timeline <- function(file, ...) {
  if (!requireNamespace("jsonlite", quietly = TRUE)) {
    stop("Package 'jsonlite' is needed for this function. Please install it.", call. = FALSE)
  }
  tl <- milestone_timeline_data(...)
  json <- jsonlite::toJSON(tl, dataframe = "rows", na = "null", auto_unbox = TRUE,
                           pretty = FALSE)
  if (grepl("\\.js$", file, ignore.case = TRUE)) {
    json <- paste0("window.MILESTONES = ", json, ";")
  }
  writeLines(json, file, useBytes = TRUE)
  invisible(tl)
}

#' @rdname milestone_timeline_data
#' @export
view_timeline <- function(dir = tempfile("milestones-timeline"), browse = interactive(), ...) {
  src <- system.file("timeline", "timeline.html", package = "milestoneR")
  if (!nzchar(src)) stop("The timeline viewer was not found in the package.", call. = FALSE)
  dir.create(dir, showWarnings = FALSE, recursive = TRUE)
  html <- file.path(dir, "timeline.html")
  file.copy(src, html, overwrite = TRUE)
  export_milestones_timeline(file.path(dir, "milestones-data.js"), ...)
  if (browse) utils::browseURL(html)
  invisible(html)
}

# "1786", "1786-1801", "550 BC", "366 BC-335 BC"
timeline_date_text <- function(start, end) {
  yr <- function(y) ifelse(y < 0, paste(-y, "BC"), as.character(y))
  ifelse(start == end, yr(start), paste0(yr(start), "\u2013", yr(end)))
}
